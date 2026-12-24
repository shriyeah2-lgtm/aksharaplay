"""Shared attempt evaluation & persistence service (used by online endpoint & offline sync)."""

import json
import re
from datetime import datetime, timezone

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.entities import Activity, Attempt, Child, SkillProgress
from app.modules.adaptive.engine import update_adaptive_state
from app.modules.rewards.service import apply_rewards
from app.schemas.dto import AttemptCreateRequest, AttemptResultResponse


def _normalize_text(text: str) -> str:
    cleaned = re.sub(r"[\s\.,!?;:\-–—।]+", " ", (text or "").strip().lower())
    return cleaned.strip()


def _evaluate_attempt(activity: Activity, req: AttemptCreateRequest) -> tuple[bool, int, str | None, str]:
    """Return (is_correct, score_0_100, error_pattern, encouraging_feedback)."""
    if activity.game_type == "letter_tracing":
        coverage = req.stroke_coverage if req.stroke_coverage is not None else 0.0
        # Gentle visual coverage threshold — explicitly NOT clinical handwriting scoring.
        is_correct = coverage >= 0.45 or req.completed
        score = max(60 if req.completed else 30, min(100, int(round(coverage * 100))))
        pattern = None if coverage >= 0.45 else "needs_tracing_guide"
        msg = (
            "Lovely tracing practice! You followed the letter shape calmly."
            if coverage >= 0.45
            else "Great try! Follow the dotted guide slowly whenever you're ready."
        )
        return is_correct, score, pattern, msg

    if activity.game_type == "read_aloud":
        if req.used_alternative_mode:
            target = _normalize_text(activity.target_answer)
            ans = _normalize_text(req.user_answer)
            is_correct = bool(target and ans == target)
            score = 100 if is_correct else 60
            pattern = None if is_correct else "reading_match_retry"
            msg = (
                "Wonderful reading match! You listened carefully."
                if is_correct
                else "Nice effort! Listen to the sentence again and give it another try."
            )
            return is_correct, score, pattern, msg

        if req.self_checked_correct is True:
            return True, 90, None, "Great job reading aloud at your own pace!"

        target = _normalize_text(activity.target_answer)
        spoken = _normalize_text(req.user_answer)
        if not spoken:
            return False, 50, "audio_unclear", "We couldn't hear clearly — no worries! Try again or use the match mode."

        target_words = set(target.split())
        spoken_words = set(spoken.split())
        overlap = len(target_words & spoken_words) / len(target_words) if target_words else 0.0
        # Forgiving threshold so accents are never penalized.
        is_correct = spoken == target or overlap >= 0.65
        score = max(55, min(100, int(round(max(overlap, 0.55) * 100)))) if is_correct else max(40, int(round(overlap * 100)))
        pattern = None if is_correct else "reading_retry"
        msg = (
            "Awesome reading! Keep going at your own pace."
            if is_correct
            else "Good try! Speech recognition isn't always exact — listen once more or try match mode."
        )
        return is_correct, score, pattern, msg

    # letter_sound and word_building
    expected = (activity.target_answer or "").strip().lower()
    actual = (req.user_answer or "").strip().lower()
    is_correct = bool(expected) and actual == expected
    if is_correct:
        score = 100 if req.hints_used == 0 else 85
        pattern = None
        msg = "Brilliant! You found the right match!" if req.hints_used == 0 else "Awesome job using the hint to solve it!"
    else:
        score = 45
        pattern = f"{activity.skill_tag}:{expected}!={actual[:16]}"
        msg = "Good effort! Mistakes help our brain learn. Want to try with a hint?"
    return is_correct, score, pattern, msg


def record_attempt(db: Session, child: Child, req: AttemptCreateRequest) -> AttemptResultResponse:
    """Idempotently record a child's attempt, update adaptive engine, and award rewards."""
    existing = db.scalar(select(Attempt).where(Attempt.client_attempt_id == req.client_attempt_id))
    if existing is not None:
        if existing.child_id != child.id:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail={"code": "attempt_id_conflict", "message": "Attempt ID belongs to another profile."},
            )
        sp = db.scalar(
            select(SkillProgress).where(
                SkillProgress.child_id == child.id,
                SkillProgress.language_code == existing.language_code,
                SkillProgress.game_type == existing.game_type,
            )
        )
        return AttemptResultResponse(
            attempt_id=existing.id,
            client_attempt_id=existing.client_attempt_id,
            duplicate=True,
            is_correct=existing.is_correct,
            score=existing.score,
            feedback_message="Already saved earlier — no duplicate counted!",
            stars_awarded=0,
            points_awarded=0,
            new_total_stars=child.total_stars,
            new_total_points=child.total_points,
            new_level=child.current_level,
            new_streak=child.current_streak,
            adaptive_status=sp.status_label if sp else "getting_started",
            adaptive_difficulty=sp.current_difficulty if sp else 1,
            adaptive_reason=sp.recommended_action if sp else "",
            newly_earned_badges=[],
        )

    activity = db.get(Activity, req.activity_id)
    if activity is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "activity_not_found", "message": f"Activity '{req.activity_id}' not found."},
        )

    is_correct, score, error_pattern, feedback = _evaluate_attempt(activity, req)
    attempted_at = req.attempted_at or datetime.now(timezone.utc)
    if attempted_at.tzinfo is None:
        attempted_at = attempted_at.replace(tzinfo=timezone.utc)

    attempt = Attempt(
        client_attempt_id=req.client_attempt_id,
        child_id=child.id,
        activity_id=activity.id,
        game_type=activity.game_type,
        language_code=activity.language_code,
        difficulty=activity.difficulty,
        response_json=json.dumps({**req.response, "user_answer": req.user_answer}, ensure_ascii=False),
        is_correct=is_correct,
        score=score,
        hints_used=req.hints_used,
        duration_ms=req.duration_ms,
        completed=req.completed,
        used_alternative_mode=req.used_alternative_mode,
        error_pattern=error_pattern,
        attempted_at=attempted_at,
        synced_at=datetime.now(timezone.utc),
    )
    db.add(attempt)
    db.flush()

    decision = update_adaptive_state(
        db,
        child_id=child.id,
        language_code=activity.language_code,
        game_type=activity.game_type,
        is_correct=is_correct,
        hints_used=req.hints_used,
        completed=req.completed,
        duration_ms=req.duration_ms,
    )

    stars, points, badges = apply_rewards(
        db,
        child=child,
        language_code=activity.language_code,
        is_correct=is_correct,
        completed=req.completed,
        hints_used=req.hints_used,
        attempted_at=attempted_at,
    )

    db.commit()
    db.refresh(child)

    return AttemptResultResponse(
        attempt_id=attempt.id,
        client_attempt_id=attempt.client_attempt_id,
        duplicate=False,
        is_correct=is_correct,
        score=score,
        feedback_message=feedback,
        stars_awarded=stars,
        points_awarded=points,
        new_total_stars=child.total_stars,
        new_total_points=child.total_points,
        new_level=child.current_level,
        new_streak=child.current_streak,
        adaptive_status=decision.status_label,
        adaptive_difficulty=decision.new_difficulty,
        adaptive_reason=decision.reason,
        newly_earned_badges=badges,
    )
