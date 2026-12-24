"""Parent analytics, history, weak-areas, and plain-language recommendations router."""

from collections import Counter, defaultdict
from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, Query
from sqlalchemy import desc, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.deps import get_current_parent, verify_parent_owns_child
from app.models.entities import (
    Activity,
    Attempt,
    ChildAchievement,
    Parent,
    Progress,
    SkillProgress,
)
from app.schemas.dto import BadgeEarnedDTO, ChildSummary

router = APIRouter(prefix="/parent", tags=["Parent Analytics & Dashboard"])

NON_MEDICAL_NOTE = (
    "These insights reflect practice activity patterns only and are NOT a medical diagnosis. "
    "If reading or writing challenges persist over time, consider speaking with a qualified educator or specialist."
)

GAME_LABELS = {
    "letter_sound": "Letter-Sound Matching",
    "word_building": "Word Building",
    "letter_tracing": "Letter Tracing",
    "read_aloud": "Read-Aloud",
}


@router.get("/children/{child_id}/overview")
def child_overview(
    child_id: str,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> dict:
    child = verify_parent_owns_child(child_id, parent, db)
    all_attempts = db.scalars(select(Attempt).where(Attempt.child_id == child.id)).all()
    today = datetime.now(timezone.utc).date()

    # Weekly activity (last 7 days) from real recorded attempts only
    daily_counts: dict[str, int] = {}
    for i in range(6, -1, -1):
        d = today - timedelta(days=i)
        daily_counts[d.isoformat()] = 0
    for a in all_attempts:
        ad = a.attempted_at.date().isoformat()
        if ad in daily_counts:
            daily_counts[ad] += 1

    earned_rows = db.scalars(
        select(ChildAchievement).where(ChildAchievement.child_id == child.id).order_by(desc(ChildAchievement.awarded_at))
    ).all()
    prog_rows = db.scalars(select(Progress).where(Progress.child_id == child.id)).all()

    return {
        "disclaimer": NON_MEDICAL_NOTE,
        "child": ChildSummary.model_validate(child).model_dump(),
        "total_sessions": len({a.attempted_at.date().isoformat() for a in all_attempts}),
        "total_completed": sum(1 for a in all_attempts if a.completed),
        "total_attempts": len(all_attempts),
        "weekly_activity": [{"date": k, "count": v} for k, v in daily_counts.items()],
        "progress_by_language": [
            {
                "language_code": p.language_code,
                "total_completed": p.total_completed,
                "total_attempts": p.total_attempts,
                "avg_accuracy": p.avg_accuracy,
            }
            for p in prog_rows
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
            for ca in earned_rows
        ],
    }


@router.get("/children/{child_id}/analytics")
def child_analytics(
    child_id: str,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> dict:
    child = verify_parent_owns_child(child_id, parent, db)
    attempts = db.scalars(
        select(Attempt).where(Attempt.child_id == child.id).order_by(Attempt.attempted_at)
    ).all()

    by_game: dict[str, dict] = defaultdict(lambda: {"attempts": 0, "correct": 0, "score_sum": 0, "hints": 0})
    trend_buckets: dict[str, list[int]] = defaultdict(list)

    for a in attempts:
        g = by_game[a.game_type]
        g["attempts"] += 1
        g["correct"] += 1 if a.is_correct else 0
        g["score_sum"] += a.score
        g["hints"] += a.hints_used
        day_key = a.attempted_at.date().isoformat()
        trend_buckets[day_key].append(100 if a.is_correct else 0)

    skills = []
    for gt, label in GAME_LABELS.items():
        g = by_game.get(gt, {"attempts": 0, "correct": 0, "score_sum": 0, "hints": 0})
        att = g["attempts"]
        skills.append(
            {
                "game_type": gt,
                "label": label,
                "attempts": att,
                "accuracy": round((g["correct"] / att) * 100.0, 1) if att else 0.0,
                "avg_score": round(g["score_sum"] / att, 1) if att else 0.0,
                "avg_hints": round(g["hints"] / att, 2) if att else 0.0,
            }
        )

    accuracy_trend = [
        {"date": d, "accuracy": round(sum(vals) / len(vals), 1), "count": len(vals)}
        for d, vals in sorted(trend_buckets.items())
    ]

    return {
        "disclaimer": NON_MEDICAL_NOTE,
        "child_id": child.id,
        "skills": skills,
        "accuracy_trend": accuracy_trend,
    }


@router.get("/children/{child_id}/history")
def child_history(
    child_id: str,
    limit: int = Query(default=40, ge=1, le=200),
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> dict:
    child = verify_parent_owns_child(child_id, parent, db)
    rows = db.scalars(
        select(Attempt)
        .where(Attempt.child_id == child.id)
        .order_by(desc(Attempt.attempted_at))
        .limit(limit)
    ).all()
    activity_map = {
        a.id: a for a in db.scalars(select(Activity).where(Activity.id.in_({r.activity_id for r in rows}))).all()
    } if rows else {}

    items = []
    for r in rows:
        act = activity_map.get(r.activity_id)
        items.append(
            {
                "id": r.id,
                "game_type": r.game_type,
                "game_label": GAME_LABELS.get(r.game_type, r.game_type),
                "language_code": r.language_code,
                "prompt_text": act.prompt_text if act else "",
                "target_answer": act.target_answer if act else "",
                "difficulty": r.difficulty,
                "is_correct": r.is_correct,
                "score": r.score,
                "hints_used": r.hints_used,
                "completed": r.completed,
                "used_alternative_mode": r.used_alternative_mode,
                "attempted_at": r.attempted_at.isoformat(),
            }
        )
    return {"child_id": child.id, "items": items}


@router.get("/children/{child_id}/weak-areas")
def child_weak_areas(
    child_id: str,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> dict:
    child = verify_parent_owns_child(child_id, parent, db)
    missed = db.scalars(
        select(Attempt).where(Attempt.child_id == child.id, Attempt.is_correct.is_(False))
    ).all()
    if not missed:
        return {
            "disclaimer": NON_MEDICAL_NOTE,
            "items": [],
            "message": "No tricky letters or words recorded yet. Keep practicing gently!",
        }

    act_map = {
        a.id: a for a in db.scalars(select(Activity).where(Activity.id.in_({m.activity_id for m in missed}))).all()
    }
    counts = Counter(m.activity_id for m in missed)
    items = []
    for act_id, count in counts.most_common(8):
        act = act_map.get(act_id)
        if act is None:
            continue
        items.append(
            {
                "activity_id": act.id,
                "language_code": act.language_code,
                "game_label": GAME_LABELS.get(act.game_type, act.game_type),
                "skill_tag": act.skill_tag.replace("_", " "),
                "item_label": act.target_answer,
                "retry_count": count,
                "plain_note": f"Took a few extra tries on '{act.target_answer}' in {GAME_LABELS.get(act.game_type, act.game_type)}.",
            }
        )
    return {"disclaimer": NON_MEDICAL_NOTE, "items": items}


@router.get("/children/{child_id}/recommendations")
def child_recommendations(
    child_id: str,
    parent: Parent = Depends(get_current_parent),
    db: Session = Depends(get_db),
) -> dict:
    child = verify_parent_owns_child(child_id, parent, db)
    skill_rows = db.scalars(select(SkillProgress).where(SkillProgress.child_id == child.id)).all()

    recs = []
    for sp in skill_rows:
        label = GAME_LABELS.get(sp.game_type, sp.game_type)
        recs.append(
            {
                "language_code": sp.language_code,
                "game_type": sp.game_type,
                "game_label": label,
                "status_label": sp.status_label,
                "current_difficulty": sp.current_difficulty,
                "suggestion": sp.recommended_action or f"Try 5 calm minutes of {label} today.",
            }
        )

    if not recs:
        recs.append(
            {
                "language_code": child.preferred_language_code,
                "game_type": "letter_sound",
                "game_label": "Letter-Sound Matching",
                "status_label": "getting_started",
                "current_difficulty": 1,
                "suggestion": "Start with 5 minutes of Letter-Sound Matching together with audio hints on.",
            }
        )

    return {"disclaimer": NON_MEDICAL_NOTE, "child_id": child.id, "recommendations": recs}
