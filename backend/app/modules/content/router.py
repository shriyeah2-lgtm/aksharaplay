"""Child learning router: languages, dashboard, activities, attempts, recommended, rewards."""

import json
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import desc, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_child
from app.models.entities import (
    Achievement,
    Activity,
    Attempt,
    Child,
    ChildAchievement,
    Language,
    Progress,
    SkillProgress,
)
from app.modules.attempts.service import record_attempt
from app.modules.rewards.service import ensure_badge_catalog
from app.schemas.dto import (
    ActivityResponse,
    AttemptCreateRequest,
    AttemptResultResponse,
    BadgeEarnedDTO,
    ChildSummary,
    LanguageResponse,
    UpdateLanguageRequest,
)

router = APIRouter(prefix="/learning", tags=["Child Learning & Games"])

ALL_GAMES = ["letter_sound", "word_building", "letter_tracing", "read_aloud"]


def _to_activity_response(a: Activity) -> ActivityResponse:
    return ActivityResponse(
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
    )


@router.get("/languages", response_model=list[LanguageResponse])
def list_languages(db: Session = Depends(get_db)) -> list[LanguageResponse]:
    langs = db.scalars(select(Language).where(Language.is_enabled.is_(True)).order_by(Language.code)).all()
    return [LanguageResponse.model_validate(l) for l in langs]


@router.patch("/language", response_model=ChildSummary)
def update_child_language(
    payload: UpdateLanguageRequest,
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> ChildSummary:
    if db.get(Language, payload.language_code) is None:
        raise HTTPException(status_code=400, detail={"code": "invalid_language", "message": "Language not available."})
    child.preferred_language_code = payload.language_code
    db.commit()
    db.refresh(child)
    return ChildSummary.model_validate(child)


@router.get("/activities", response_model=list[ActivityResponse])
def list_activities(
    language: str | None = Query(default=None),
    game_type: str | None = Query(default=None),
    difficulty: int | None = Query(default=None, ge=1, le=3),
    limit: int = Query(default=30, ge=1, le=100),
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> list[ActivityResponse]:
    lang = language or child.preferred_language_code
    stmt = select(Activity).where(Activity.language_code == lang, Activity.is_validated.is_(True))
    if game_type:
        stmt = stmt.where(Activity.game_type == game_type)
    if difficulty is not None:
        stmt = stmt.where(Activity.difficulty <= difficulty)
    stmt = stmt.order_by(Activity.game_type, Activity.difficulty, Activity.sort_order).limit(limit)
    rows = db.scalars(stmt).all()
    return [_to_activity_response(r) for r in rows]


@router.get("/recommended")
def get_recommended(
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> dict:
    lang = child.preferred_language_code
    skills = {
        s.game_type: s
        for s in db.scalars(
            select(SkillProgress).where(SkillProgress.child_id == child.id, SkillProgress.language_code == lang)
        ).all()
    }
    recommendations = []
    for gt in ALL_GAMES:
        sp = skills.get(gt)
        diff = sp.current_difficulty if sp else 1
        status_label = sp.status_label if sp else "getting_started"
        reason = sp.recommended_action if sp else "A great game to start exploring today!"
        activities = db.scalars(
            select(Activity)
            .where(Activity.language_code == lang, Activity.game_type == gt, Activity.difficulty <= diff)
            .order_by(Activity.difficulty.desc(), Activity.sort_order)
            .limit(2)
        ).all()
        recommendations.append(
            {
                "game_type": gt,
                "target_difficulty": diff,
                "status_label": status_label,
                "reason": reason,
                "activities": [_to_activity_response(a).model_dump() for a in activities],
            }
        )
    return {"language_code": lang, "items": recommendations}


@router.get("/dashboard")
def get_dashboard(
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> dict:
    lang = child.preferred_language_code
    language = db.get(Language, lang)
    prog = db.scalar(select(Progress).where(Progress.child_id == child.id, Progress.language_code == lang))
    today = datetime.now(timezone.utc).date()
    daily_completed = prog.daily_completed_count if (prog and prog.daily_date == today) else 0

    earned_rows = db.scalars(
        select(ChildAchievement).where(ChildAchievement.child_id == child.id).order_by(desc(ChildAchievement.awarded_at))
    ).all()
    badges = [
        BadgeEarnedDTO(
            code=ca.achievement.code,
            title=ca.achievement.title,
            description=ca.achievement.description,
            icon_key=ca.achievement.icon_key,
            points_bonus=ca.achievement.points_bonus,
            awarded_at=ca.awarded_at,
            earned=True,
        ).model_dump()
        for ca in earned_rows
    ]

    recent = db.scalars(
        select(Attempt)
        .where(Attempt.child_id == child.id)
        .order_by(desc(Attempt.attempted_at))
        .limit(5)
    ).all()

    return {
        "child": ChildSummary.model_validate(child).model_dump(),
        "language": LanguageResponse.model_validate(language).model_dump() if language else None,
        "daily_goal": {
            "target_activities": child.daily_goal_activities,
            "completed_today": daily_completed,
            "target_minutes": child.daily_goal_minutes,
        },
        "progress": {
            "total_completed": prog.total_completed if prog else 0,
            "total_attempts": prog.total_attempts if prog else 0,
            "avg_accuracy": prog.avg_accuracy if prog else 0.0,
        },
        "badges": badges,
        "recent_attempts": [
            {
                "id": a.id,
                "game_type": a.game_type,
                "language_code": a.language_code,
                "score": a.score,
                "is_correct": a.is_correct,
                "attempted_at": a.attempted_at.isoformat(),
            }
            for a in recent
        ],
        "recommended": get_recommended(child=child, db=db)["items"],
    }


@router.post("/attempts", response_model=AttemptResultResponse)
def submit_attempt(
    payload: AttemptCreateRequest,
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> AttemptResultResponse:
    return record_attempt(db, child, payload)


@router.get("/rewards")
def get_rewards(
    child: Child = Depends(get_current_child),
    db: Session = Depends(get_db),
) -> dict:
    ensure_badge_catalog(db)
    all_badges = db.scalars(select(Achievement).order_by(Achievement.title)).all()
    earned_map = {
        ca.achievement_id: ca.awarded_at
        for ca in db.scalars(select(ChildAchievement).where(ChildAchievement.child_id == child.id)).all()
    }
    return {
        "total_stars": child.total_stars,
        "total_points": child.total_points,
        "current_level": child.current_level,
        "current_streak": child.current_streak,
        "badges": [
            BadgeEarnedDTO(
                code=b.code,
                title=b.title,
                description=b.description,
                icon_key=b.icon_key,
                points_bonus=b.points_bonus,
                awarded_at=earned_map.get(b.id),
                earned=b.id in earned_map,
            ).model_dump()
            for b in all_badges
        ],
    }
