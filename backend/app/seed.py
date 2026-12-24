"""Idempotent seed script for languages, validated datasets, badges, and synthetic demo profiles."""

import json
from datetime import datetime, timedelta, timezone
from pathlib import Path

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.security import hash_secret
from app.models.entities import Activity, Child, Consent, Language, Parent
from app.modules.attempts.service import record_attempt
from app.modules.rewards.service import ensure_badge_catalog
from app.schemas.dto import AttemptCreateRequest

DATASETS_DIR = Path(__file__).parent / "datasets"


def seed_content(db: Session) -> None:
    """Seed languages, validated learning activities, and achievement badges."""
    ensure_badge_catalog(db)

    for dataset_name in ("en.json", "ta.json", "hi.json"):
        path = DATASETS_DIR / dataset_name
        data = json.loads(path.read_text(encoding="utf-8"))
        lang_data = data["language"]

        existing_lang = db.get(Language, lang_data["code"])
        if existing_lang is None:
            db.add(Language(**lang_data))
        else:
            for k, v in lang_data.items():
                setattr(existing_lang, k, v)
        db.flush()

        for item in data["activities"]:
            act_id = item["id"]
            existing_act = db.get(Activity, act_id)
            fields = {
                "language_code": lang_data["code"],
                "game_type": item["game_type"],
                "skill_tag": item["skill_tag"],
                "difficulty": item["difficulty"],
                "prompt_text": item["prompt_text"],
                "audio_text": item["audio_text"],
                "target_answer": item["target_answer"],
                "options_json": json.dumps(item.get("options", []), ensure_ascii=False),
                "hint_text": item.get("hint_text", ""),
                "image_key": item.get("image_key"),
                "stroke_guides_json": json.dumps(item.get("stroke_guides", []), ensure_ascii=False),
                "sort_order": item.get("sort_order", 0),
                "is_validated": True,
            }
            if existing_act is None:
                db.add(Activity(id=act_id, **fields))
            else:
                for k, v in fields.items():
                    setattr(existing_act, k, v)
    db.commit()


def seed_demo_data(db: Session) -> None:
    """Seed synthetic demo parent + 2 children for hackathon demo (no real personal data)."""
    demo_email = "parent.demo@aksharaplay.local"
    parent = db.scalar(select(Parent).where(Parent.email == demo_email))
    if parent is None:
        parent = Parent(
            email=demo_email,
            password_hash=hash_secret("DemoParent123!"),
            display_name="Priya (Demo Parent)",
            role="parent",
        )
        db.add(parent)
        db.flush()

        db.add(
            Consent(
                parent_id=parent.id,
                consent_version="1.0",
                accepted_data_policy=True,
                accepted_audio_policy=True,
                accepted_non_medical_notice=True,
            )
        )
        db.commit()

    # Demo Child 1: English learner
    child1 = db.scalar(select(Child).where(Child.login_code == "PLAY24"))
    if child1 is None:
        child1 = Child(
            parent_id=parent.id,
            nickname="Aarav",
            age=7,
            avatar_key="owl",
            preferred_language_code="en",
            login_code="PLAY24",
            pin_hash=hash_secret("1234"),
            daily_goal_minutes=10,
            daily_goal_activities=3,
        )
        db.add(child1)
        db.commit()
        db.refresh(child1)

        now = datetime.now(timezone.utc)
        sample_attempts = [
            ("demo-a-01", "en-ls-01", "a", 0, 4),
            ("demo-a-02", "en-ls-02", "d", 1, 3),  # gentle b/d practice signal
            ("demo-a-03", "en-ls-03", "d", 0, 3),
            ("demo-a-04", "en-wb-01", "cat", 0, 2),
            ("demo-a-05", "en-wb-02", "sun", 1, 1),
            ("demo-a-06", "en-tr-01", "A", 0, 0),
        ]
        for cid, act_id, ans, hints, days_ago in sample_attempts:
            record_attempt(
                db,
                child1,
                AttemptCreateRequest(
                    client_attempt_id=cid,
                    activity_id=act_id,
                    user_answer=ans,
                    hints_used=hints,
                    duration_ms=14000,
                    completed=True,
                    stroke_coverage=0.78 if act_id.startswith("en-tr") else None,
                    attempted_at=now - timedelta(days=days_ago),
                ),
            )

    # Demo Child 2: Tamil learner
    child2 = db.scalar(select(Child).where(Child.login_code == "TAM123"))
    if child2 is None:
        child2 = Child(
            parent_id=parent.id,
            nickname="Kavi",
            age=8,
            avatar_key="fox",
            preferred_language_code="ta",
            login_code="TAM123",
            pin_hash=hash_secret("4321"),
            daily_goal_minutes=10,
            daily_goal_activities=3,
        )
        db.add(child2)
        db.commit()
        db.refresh(child2)

        now = datetime.now(timezone.utc)
        for cid, act_id, ans, days_ago in [
            ("demo-k-01", "ta-ls-01", "அ", 2),
            ("demo-k-02", "ta-wb-01", "கல்", 1),
            ("demo-k-03", "ta-ra-01", "மரம்", 0),
        ]:
            record_attempt(
                db,
                child2,
                AttemptCreateRequest(
                    client_attempt_id=cid,
                    activity_id=act_id,
                    user_answer=ans,
                    hints_used=0,
                    duration_ms=16000,
                    completed=True,
                    used_alternative_mode=act_id.startswith("ta-ra"),
                    attempted_at=now - timedelta(days=days_ago),
                ),
            )


def run_seed() -> None:
    db = SessionLocal()
    try:
        seed_content(db)
        seed_demo_data(db)
    finally:
        db.close()


if __name__ == "__main__":
    run_seed()
    print("AksharaPlay seed complete.")
