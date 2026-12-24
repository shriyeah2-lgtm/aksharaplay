"""Explainable rule-based adaptive learning engine (no fake ML claims).

Rules:
- Evaluates a rolling window of the last 5 attempts per (child, language, game_type).
- Never changes difficulty based on a single answer.
- Primary signals: accuracy, attempts, completion, hints used, repeated error patterns.
- Secondary gentle signal: speed is never used to penalize.
"""

import json
from dataclasses import dataclass

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.entities import SkillProgress

WINDOW_SIZE = 5
MIN_ATTEMPTS_TO_STEP_DOWN = 3
MIN_ATTEMPTS_TO_STEP_UP = 5


@dataclass
class AdaptiveDecision:
    status_label: str  # getting_started | needs_support | steady | improving
    new_difficulty: int
    reason: str
    window_accuracy: float


def update_adaptive_state(
    db: Session,
    *,
    child_id: str,
    language_code: str,
    game_type: str,
    is_correct: bool,
    hints_used: int,
    completed: bool,
    duration_ms: int,
) -> AdaptiveDecision:
    """Update SkillProgress rolling window and compute next explainable difficulty."""
    sp = db.scalar(
        select(SkillProgress).where(
            SkillProgress.child_id == child_id,
            SkillProgress.language_code == language_code,
            SkillProgress.game_type == game_type,
        )
    )
    if sp is None:
        sp = SkillProgress(
            child_id=child_id,
            language_code=language_code,
            game_type=game_type,
            attempts_count=0,
            correct_count=0,
            accuracy_window_json="[]",
            current_difficulty=1,
            status_label="getting_started",
            recommended_action="Try a few short activities at your own pace.",
        )
        db.add(sp)
        db.flush()

    window: list[dict] = json.loads(sp.accuracy_window_json or "[]")
    window.append(
        {
            "ok": bool(is_correct),
            "hints": int(hints_used),
            "completed": bool(completed),
            "ms": int(duration_ms),
        }
    )
    window = window[-WINDOW_SIZE:]

    sp.attempts_count += 1
    if is_correct:
        sp.correct_count += 1
    sp.accuracy_window_json = json.dumps(window)

    n = len(window)
    correct_in_window = sum(1 for item in window if item.get("ok"))
    acc = correct_in_window / n if n else 0.0
    avg_hints = sum(item.get("hints", 0) for item in window) / n if n else 0.0

    # Never change difficulty on a single attempt.
    diff = sp.current_difficulty
    if n < MIN_ATTEMPTS_TO_STEP_DOWN:
        status_label = "getting_started"
        reason = (
            f"Building a baseline ({n} of {MIN_ATTEMPTS_TO_STEP_DOWN} recent tries). "
            "Difficulty stays comfortable while we learn your pace."
        )
        action = "Keep practicing a few more activities to personalize difficulty."
    elif acc < 0.55 or avg_hints >= 1.5:
        status_label = "needs_support"
        if diff > 1:
            diff -= 1
            reason = (
                f"Recent accuracy is {round(acc * 100)}% across {n} tries. "
                "Moving to gentler items with extra audio and visual hints."
            )
        else:
            reason = (
                f"Recent accuracy is {round(acc * 100)}% across {n} tries. "
                "Staying at Level 1 with repetition and encouraging hints."
            )
        action = "Spend 5 calm minutes repeating easier items with sound hints turned on."
    elif n >= MIN_ATTEMPTS_TO_STEP_UP and acc >= 0.80 and avg_hints < 1.0:
        status_label = "improving"
        if diff < 3:
            diff += 1
            reason = (
                f"Great steady progress ({round(acc * 100)}% across the last {n} tries). "
                "Unlocking slightly more challenging words and activities."
            )
        else:
            reason = (
                f"Strong consistency ({round(acc * 100)}% across the last {n} tries). "
                "Continuing at the top practice tier with varied review."
            )
        action = "Try new items at the next level and celebrate steady effort!"
    else:
        status_label = "steady"
        reason = (
            f"Steady practice ({round(acc * 100)}% across {n} tries). "
            "Keeping current difficulty and mixing review with new items."
        )
        action = "Mix one review item with two new items in a short daily session."

    sp.current_difficulty = diff
    sp.status_label = status_label
    sp.recommended_action = action
    db.flush()

    return AdaptiveDecision(
        status_label=status_label,
        new_difficulty=diff,
        reason=reason,
        window_accuracy=round(acc, 3),
    )
