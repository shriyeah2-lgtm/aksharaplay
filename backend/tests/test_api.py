"""Comprehensive Pytest suite covering auth, consent, RBAC, ownership, games, adaptive engine, rewards, analytics, and offline sync."""

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.core.database import Base, get_db
from app.main import app
from app.seed import seed_content


@pytest.fixture()
def client():
    test_engine = create_engine(
        "sqlite://",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
        future=True,
    )

    @event.listens_for(test_engine, "connect")
    def _pragma(dbapi_conn, _rec):
        cur = dbapi_conn.cursor()
        cur.execute("PRAGMA foreign_keys=ON")
        cur.close()

    Base.metadata.create_all(bind=test_engine)
    TestingSession = sessionmaker(bind=test_engine, autoflush=False, autocommit=False, future=True)

    db = TestingSession()
    seed_content(db)
    db.close()

    def override_get_db():
        db_s = TestingSession()
        try:
            yield db_s
        finally:
            db_s.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as tc:
        yield tc
    app.dependency_overrides.clear()
    test_engine.dispose()


def _register_and_consent(client: TestClient, email: str = "p1@example.com") -> tuple[str, dict]:
    reg = client.post(
        "/auth/parent/register",
        json={"email": email, "password": "StrongPassword123!", "display_name": "Parent One"},
    )
    assert reg.status_code == 201, reg.text
    token = reg.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}
    consent = client.post(
        "/children/consents",
        headers=headers,
        json={
            "accepted_data_policy": True,
            "accepted_audio_policy": True,
            "accepted_non_medical_notice": True,
        },
    )
    assert consent.status_code == 201, consent.text
    return token, headers


def test_health_and_languages(client: TestClient):
    res = client.get("/health")
    assert res.status_code == 200
    assert set(res.json()["languages"]) == {"en", "ta", "hi"}


def test_parent_auth_consent_gate_and_logout(client: TestClient):
    reg = client.post(
        "/auth/parent/register",
        json={"email": "gate@example.com", "password": "StrongPassword123!", "display_name": "Gate Parent"},
    )
    assert reg.status_code == 201
    token = reg.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Duplicate email blocked
    dup = client.post(
        "/auth/parent/register",
        json={"email": "gate@example.com", "password": "StrongPassword123!", "display_name": "Dup"},
    )
    assert dup.status_code == 409

    # Child creation blocked without consent
    blocked = client.post(
        "/children",
        headers=headers,
        json={"nickname": "Tara", "age": 7, "preferred_language_code": "en", "pin": "1234"},
    )
    assert blocked.status_code == 403
    assert blocked.json()["error"]["code"] == "consent_required"

    # Password reset flow (dev mode)
    req = client.post("/auth/parent/password-reset/request", json={"email": "gate@example.com"})
    assert req.status_code == 200
    reset_tok = req.json()["dev_reset_token"]
    conf = client.post(
        "/auth/parent/password-reset/confirm",
        json={"email": "gate@example.com", "reset_token": reset_tok, "new_password": "NewPassword456!"},
    )
    assert conf.status_code == 200

    # Logout invalidates JWT
    out = client.post("/auth/parent/logout", headers=headers)
    assert out.status_code == 200
    after = client.get("/children", headers=headers)
    assert after.status_code == 401

    # New password works
    login = client.post(
        "/auth/parent/login",
        json={"email": "gate@example.com", "password": "NewPassword456!"},
    )
    assert login.status_code == 200


def test_ownership_isolation_and_child_login(client: TestClient):
    _, h1 = _register_and_consent(client, "owner1@example.com")
    _, h2 = _register_and_consent(client, "owner2@example.com")

    c_res = client.post(
        "/children",
        headers=h1,
        json={"nickname": "Mia", "age": 6, "avatar_key": "cat", "preferred_language_code": "ta", "pin": "2468"},
    )
    assert c_res.status_code == 201
    child = c_res.json()

    # Second parent cannot read, edit, delete, or view analytics of first parent's child
    assert client.get(f"/children/{child['id']}", headers=h2).status_code == 404
    assert client.patch(f"/children/{child['id']}", headers=h2, json={"nickname": "Hacked"}).status_code == 404
    assert client.delete(f"/children/{child['id']}", headers=h2).status_code == 404
    assert client.get(f"/parent/children/{child['id']}/overview", headers=h2).status_code == 404

    # Child cannot login with wrong PIN
    bad = client.post("/auth/child/login", json={"login_code": child["login_code"], "pin": "0000"})
    assert bad.status_code == 401

    # Parent resets PIN and child logs in
    rst = client.post(f"/children/{child['id']}/reset-pin", headers=h1, json={"new_pin": "9876"})
    assert rst.status_code == 200

    good = client.post("/auth/child/login", json={"login_code": child["login_code"], "pin": "9876"})
    assert good.status_code == 200
    ch_headers = {"Authorization": f"Bearer {good.json()['access_token']}"}

    # Child cannot access parent endpoints
    assert client.get("/children", headers=ch_headers).status_code == 403
    # Parent cannot access child-only learning endpoints
    assert client.get("/learning/dashboard", headers=h1).status_code == 403

    # Child switches language and gets real Tamil/Hindi content
    ta_acts = client.get("/learning/activities?language=ta&game_type=letter_sound", headers=ch_headers)
    assert ta_acts.status_code == 200
    assert any(a["target_answer"] == "அ" for a in ta_acts.json())

    sw = client.patch("/learning/language", headers=ch_headers, json={"language_code": "hi"})
    assert sw.status_code == 200
    assert sw.json()["preferred_language_code"] == "hi"
    hi_acts = client.get("/learning/activities?game_type=letter_sound", headers=ch_headers)
    assert hi_acts.status_code == 200
    assert any(a["target_answer"] == "अ" for a in hi_acts.json())


def test_adaptive_engine_rewards_and_idempotent_sync(client: TestClient):
    _, h1 = _register_and_consent(client, "learner@example.com")
    child = client.post(
        "/children",
        headers=h1,
        json={"nickname": "Rohan", "age": 8, "preferred_language_code": "en", "pin": "1111"},
    ).json()
    ch_tok = client.post("/auth/child/login", json={"login_code": child["login_code"], "pin": "1111"}).json()["access_token"]
    ch_headers = {"Authorization": f"Bearer {ch_tok}"}

    # First attempt should NOT change difficulty and MUST award First Step badge
    first = client.post(
        "/learning/attempts",
        headers=ch_headers,
        json={
            "client_attempt_id": "att-unique-0001",
            "activity_id": "en-ls-01",
            "user_answer": "a",
            "hints_used": 0,
            "completed": True,
        },
    )
    assert first.status_code == 200
    f_body = first.json()
    assert f_body["adaptive_difficulty"] == 1
    assert f_body["adaptive_status"] == "getting_started"
    assert any(b["code"] == "first_step" for b in f_body["newly_earned_badges"])

    # Submitting the exact same client_attempt_id again is idempotent (no duplicate rewards)
    dup = client.post(
        "/learning/attempts",
        headers=ch_headers,
        json={
            "client_attempt_id": "att-unique-0001",
            "activity_id": "en-ls-01",
            "user_answer": "a",
            "hints_used": 0,
            "completed": True,
        },
    )
    assert dup.status_code == 200
    assert dup.json()["duplicate"] is True
    assert dup.json()["stars_awarded"] == 0
    assert dup.json()["points_awarded"] == 0

    # Complete 4 more correct letter_sound attempts -> difficulty steps up to 2, badges awarded once
    batch_payload = {
        "client_batch_id": "batch-offline-001",
        "device_id": "test-android",
        "attempts": [
            {"client_attempt_id": "att-unique-0002", "activity_id": "en-ls-02", "user_answer": "b", "hints_used": 0, "completed": True},
            {"client_attempt_id": "att-unique-0003", "activity_id": "en-ls-03", "user_answer": "d", "hints_used": 0, "completed": True},
            {"client_attempt_id": "att-unique-0004", "activity_id": "en-ls-04", "user_answer": "m", "hints_used": 0, "completed": True},
            {"client_attempt_id": "att-unique-0005", "activity_id": "en-ls-05", "user_answer": "s", "hints_used": 0, "completed": True},
            # Include a duplicate from earlier to verify mixed batch dedup
            {"client_attempt_id": "att-unique-0001", "activity_id": "en-ls-01", "user_answer": "a", "hints_used": 0, "completed": True},
        ],
    }
    sync = client.post("/sync/push", headers=ch_headers, json=batch_payload)
    assert sync.status_code == 200
    s_body = sync.json()
    assert s_body["accepted_count"] == 4
    assert s_body["duplicate_count"] == 1
    assert s_body["failed_count"] == 0

    # Re-sending the same batch is safe & idempotent
    sync_dup = client.post("/sync/push", headers=ch_headers, json=batch_payload)
    assert sync_dup.status_code == 200
    assert sync_dup.json()["duplicate_batch"] is True

    # Check adaptive difficulty stepped up to 2 after 5 strong attempts
    last_res = [r for r in s_body["results"] if r["client_attempt_id"] == "att-unique-0005"][0]
    assert last_res["adaptive_difficulty"] == 2
    assert last_res["adaptive_status"] == "improving"

    # Rewards endpoint shows no duplicate badges
    rewards = client.get("/learning/rewards", headers=ch_headers).json()
    earned_codes = [b["code"] for b in rewards["badges"] if b["earned"]]
    assert "first_step" in earned_codes
    assert "letter_explorer" in earned_codes
    assert "sound_detective" in earned_codes
    assert len(earned_codes) == len(set(earned_codes))

    # Parent analytics & overview reflect real data + non-medical disclaimer
    ov = client.get(f"/parent/children/{child['id']}/overview", headers=h1).json()
    assert ov["total_attempts"] == 5
    assert "NOT a medical diagnosis" in ov["disclaimer"]

    an = client.get(f"/parent/children/{child['id']}/analytics", headers=h1).json()
    ls_skill = [s for s in an["skills"] if s["game_type"] == "letter_sound"][0]
    assert ls_skill["attempts"] == 5
    assert ls_skill["accuracy"] == 100.0
