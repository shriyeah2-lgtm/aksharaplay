"""Parent consent & child profile CRUD router (with strict ownership checks)."""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_parent, verify_parent_owns_child
from app.core.security import generate_login_code, hash_secret
from app.models.entities import Child, Consent, Language, Parent
from app.schemas.dto import (
    ChildCreateRequest,
    ChildSummary,
    ChildUpdateRequest,
    ConsentCreateRequest,
    ConsentResponse,
    ResetPinRequest,
)

router = APIRouter(prefix="/children", tags=["Parent Consents & Child Profiles"])


def _require_consent(db: Session, parent_id: str) -> None:
    active = db.scalar(
        select(Consent).where(
            Consent.parent_id == parent_id,
            Consent.revoked_at.is_(None),
        )
    )
    if active is None:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={
                "code": "consent_required",
                "message": "Parental consent must be accepted before creating child profiles.",
            },
        )


def _unique_login_code(db: Session) -> str:
    for _ in range(20):
        code = generate_login_code(6)
        if db.scalar(select(Child).where(Child.login_code == code)) is None:
            return code
    raise HTTPException(status_code=500, detail={"code": "code_generation_failed", "message": "Please try again."})


@router.post("/consents", response_model=ConsentResponse, status_code=status.HTTP_201_CREATED)
def record_consent(
    payload: ConsentCreateRequest,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> ConsentResponse:
    if payload.child_id:
        verify_parent_owns_child(payload.child_id, parent, db)
    consent = Consent(
        parent_id=parent.id,
        child_id=payload.child_id,
        consent_version=payload.consent_version,
        accepted_data_policy=payload.accepted_data_policy,
        accepted_audio_policy=payload.accepted_audio_policy,
        accepted_non_medical_notice=payload.accepted_non_medical_notice,
    )
    db.add(consent)
    db.commit()
    db.refresh(consent)
    return ConsentResponse.model_validate(consent)


@router.get("/consents", response_model=list[ConsentResponse])
def list_consents(
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> list[ConsentResponse]:
    rows = db.scalars(select(Consent).where(Consent.parent_id == parent.id)).all()
    return [ConsentResponse.model_validate(r) for r in rows]


@router.get("", response_model=list[ChildSummary])
def list_children(
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> list[ChildSummary]:
    rows = db.scalars(
        select(Child).where(Child.parent_id == parent.id, Child.is_active.is_(True)).order_by(Child.created_at)
    ).all()
    return [ChildSummary.model_validate(r) for r in rows]


@router.post("", response_model=ChildSummary, status_code=status.HTTP_201_CREATED)
def create_child(
    payload: ChildCreateRequest,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> ChildSummary:
    _require_consent(db, parent.id)
    if db.get(Language, payload.preferred_language_code) is None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "invalid_language", "message": "Selected language is not available."},
        )

    child = Child(
        parent_id=parent.id,
        nickname=payload.nickname.strip(),
        age=payload.age,
        avatar_key=payload.avatar_key,
        preferred_language_code=payload.preferred_language_code,
        login_code=_unique_login_code(db),
        pin_hash=hash_secret(payload.pin),
        daily_goal_minutes=payload.daily_goal_minutes,
        daily_goal_activities=payload.daily_goal_activities,
    )
    db.add(child)
    db.commit()
    db.refresh(child)
    return ChildSummary.model_validate(child)


@router.get("/{child_id}", response_model=ChildSummary)
def get_child(
    child_id: str,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> ChildSummary:
    child = verify_parent_owns_child(child_id, parent, db)
    return ChildSummary.model_validate(child)


@router.patch("/{child_id}", response_model=ChildSummary)
def update_child(
    child_id: str,
    payload: ChildUpdateRequest,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> ChildSummary:
    child = verify_parent_owns_child(child_id, parent, db)
    if payload.nickname is not None:
        child.nickname = payload.nickname.strip()
    if payload.age is not None:
        child.age = payload.age
    if payload.avatar_key is not None:
        child.avatar_key = payload.avatar_key
    if payload.preferred_language_code is not None:
        if db.get(Language, payload.preferred_language_code) is None:
            raise HTTPException(status_code=400, detail={"code": "invalid_language", "message": "Language unavailable."})
        child.preferred_language_code = payload.preferred_language_code
    if payload.daily_goal_minutes is not None:
        child.daily_goal_minutes = payload.daily_goal_minutes
    if payload.daily_goal_activities is not None:
        child.daily_goal_activities = payload.daily_goal_activities
    db.commit()
    db.refresh(child)
    return ChildSummary.model_validate(child)


@router.delete("/{child_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_child(
    child_id: str,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> None:
    child = verify_parent_owns_child(child_id, parent, db)
    db.delete(child)
    db.commit()


@router.post("/{child_id}/reset-pin")
def reset_child_pin(
    child_id: str,
    payload: ResetPinRequest,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> dict:
    child = verify_parent_owns_child(child_id, parent, db)
    child.pin_hash = hash_secret(payload.new_pin)
    db.commit()
    return {"message": "Child PIN updated successfully.", "login_code": child.login_code}
