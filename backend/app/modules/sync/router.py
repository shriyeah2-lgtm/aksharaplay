"""Idempotent offline-first sync router for queued attempts and content pull."""

import json
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Query
from sqlalchemy import desc, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_child
from app.models.entities import (
    Activity,
    Child,
    ChildAchievement,
    Language,
    Progress,
    SkillProgress,
    SyncRecord,
)
from app.modules.attempts.service import record_attempt
from app.schemas.dto import (
    ActivityResponse,
    AttemptResultResponse,
    BadgeEarnedDTO,
    LanguageResponse,
    SyncPushRequest,
    SyncPushResponse,
)

router = APIRouter(prefix="/sync", tags=["Offline Sync"])


@router.post("/push", response_model=SyncPushResponse)
def push_offline_attempts(
    payload: SyncPushRequest,
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> SyncPushResponse:
    existing_batch = db.scalar(
        select(SyncRecord).where(SyncRecord.client_batch_id == payload.client_batch_id)
    )
    if existing_batch is not None:
        return SyncPushResponse(
            batch_id=existing_batch.client_batch_id,
            duplicate_batch=True,
            received_count=existing_batch.received_count,
            accepted_count=0,
            duplicate_count=existing_batch.received_count,
            failed_count=0,
            results=[],
            errors=[],
        )

    results: list[AttemptResultResponse] = []
    errors: list[dict[str, str]] = []
    accepted = 0
    duplicates = 0

    for item in payload.attempts:
        try:
            res = record_attempt(db, child, item)
            results.append(res)
            if res.duplicate:
                duplicates += 1
            else:
                accepted += 1
        except Exception as exc:
            db.rollback()
            errors.append(
                {
                    "client_attempt_id": item.client_attempt_id,
                    "error": str(getattr(exc, "detail", exc)),
                }
            )

    record = SyncRecord(
        client_batch_id=payload.client_batch_id,
        child_id=child.id,
        device_id=payload.device_id,
        received_count=len(payload.attempts),
        accepted_count=accepted,
        duplicate_count=duplicates,
        status="completed" if not errors else "partial",
        error_summary=json.dumps(errors)[:1000] if errors else "",
    )
    db.add(record)
    db.commit()

    return SyncPushResponse(
        batch_id=payload.client_batch_id,
        duplicate_batch=False,
        received_count=len(payload.attempts),
        accepted_count=accepted,
        duplicate_count=duplicates,
        failed_count=len(errors),
        results=results,
        errors=errors,
    )


@router.get("/pull")
def pull_offline_bundle(
    language: str | None = Query(default=None),
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> dict:
    langs = db.scalars(select(Language).where(Language.is_enabled.is_(True))).all()
    act_stmt = select(Activity).where(Activity.is_validated.is_(True))
    if language:
        act_stmt = act_stmt.where(Activity.language_code == language)
    activities = db.scalars(act_stmt.order_by(Activity.language_code, Activity.game_type, Activity.sort_order)).all()

    skills = db.scalars(select(SkillProgress).where(SkillProgress.child_id == child.id)).all()
    progress_rows = db.scalars(select(Progress).where(Progress.child_id == child.id)).all()
    badges = db.scalars(select(ChildAchievement).where(ChildAchievement.child_id == child.id)).all()

    return {
        "server_time": datetime.now(timezone.utc).isoformat(),
        "languages": [LanguageResponse.model_validate(l).model_dump() for l in langs],
        "activities": [
            ActivityResponse(
                id=a.id,
                language_code=a.language_code,
                game_type=a.game_type,
                skill_tag=a.skill_tag,
                difficulty=a.difficulty,
                prompt_text=a.prompt_text,
                audio_text=a.audio_text,
                target_answer=a.target_answer,
                options=json.loads(a.options_json or "[]"),
                hint_text=a.hint_text,
                image_key=a.image_key,
                stroke_guides=json.loads(a.stroke_guides_json or "[]"),
                sort_order=a.sort_order,
            ).model_dump()
            for a in activities
        ],
        "skill_progress": [
            {
                "language_code": s.language_code,
                "game_type": s.game_type,
                "current_difficulty": s.current_difficulty,
                "status_label": s.status_label,
                "recommended_action": s.recommended_action,
            }
            for s in skills
        ],
        "progress": [
            {
                "language_code": p.language_code,
                "total_completed": p.total_completed,
                "avg_accuracy": p.avg_accuracy,
            }
            for p in progress_rows
        ],
        "badges": [
            BadgeEarnedDTO(
                code=ca.achievement.code,
                title=ca.achievement.title,
                description=ca.achievement.description,
                icon_key=ca.achievement.icon_key,
                points_bonus=ca.achievement.points_bonus,
                awarded_at=ca.awarded_at,
                earned=True,
            ).model_dump()
            for ca in badges
        ],
        "child_stats": {
            "total_stars": child.total_stars,
            "total_points": child.total_points,
            "current_level": child.current_level,
            "current_streak": child.current_streak,
        },
    }


@router.get("/status")
def sync_status(
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> dict:
    last_records = db.scalars(
        select(SyncRecord).where(SyncRecord.child_id == child.id).order_by(desc(SyncRecord.created_at)).limit(5)
    ).all()
    return {
        "child_id": child.id,
        "last_synced_at": last_records[0].created_at.isoformat() if last_records else None,
        "recent_batches": [
            {
                "batch_id": r.client_batch_id,
                "received": r.received_count,
                "accepted": r.accepted_count,
                "duplicates": r.duplicate_count,
                "status": r.status,
                "created_at": r.created_at.isoformat(),
            }
            for r in last_records
        ],
    }
