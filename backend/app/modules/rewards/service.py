"""Backend-only gamification & rewards engine (duplicate-proof badges, zero penalties)."""

from datetime import date, timedelta, timezone, datetime

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.models.entities import (
    Achievement,
    Attempt,
    Child,
    ChildAchievement,
    Progress,
)
from app.schemas.dto import BadgeEarnedDTO

BADGE_CATALOG: list[dict] = [
    {
        "code": "first_step",
        "title": "First Step",
        "description": "Completed your very first learning activity!",
        "icon_key": "footprint",
        "points_bonus": 15,
    },
    {
        "code": "letter_explorer",
        "title": "Letter Explorer",
        "description": "Completed 5 Letter-Sound Matching activities.",
        "icon_key": "explore",
        "points_bonus": 25,
    },
    {
        "code": "sound_detective",
        "title": "Sound Detective",
        "description": "Achieved 80% or higher across 5+ Letter-Sound tries.",
        "icon_key": "hearing",
        "points_bonus": 35,
    },
    {
        "code": "word_builder",
        "title": "Word Builder",
        "description": "Completed 5 Word Building activities.",
        "icon_key": "construction",
        "points_bonus": 25,
    },
    {
        "code": "reading_star",
        "title": "Reading Star",
        "description": "Completed 5 Read-Aloud or Reading activities.",
        "icon_key": "menu_book",
        "points_bonus": 30,
    },
    {
        "code": "learning_champion",
        "title": "Learning Champion",
        "description": "Tried all 4 games and reached Level 3.",
        "icon_key": "emoji_events",
        "points_bonus": 50,
    },
]


def ensure_badge_catalog(db: Session) -> None:
    existing = {a.code for a in db.scalars(select(Achievement)).all()}
    for item in BADGE_CATALOG:
        if item["code"] not in existing:
            db.add(Achievement(**item))
    db.flush()


def compute_level(total_points: int) -> int:
    """Gentle leveling curve: every 60 points advances a level."""
    return max(1, (total_points // 60) + 1)


def update_streak(child: Child, activity_date: date) -> int:
    if child.last_active_date is None:
        child.current_streak = 1
        child.last_active_date = activity_date
    elif activity_date == child.last_active_date:
        pass
    elif activity_date == child.last_active_date + timedelta(days=1):
        child.current_streak += 1
        child.last_active_date = activity_date
    elif activity_date > child.last_active_date:
        # Gentle restart without harsh penalty message.
        child.current_streak = 1
        child.last_active_date = activity_date
    return child.current_streak


def apply_rewards(
    db: Session,
    *,
    child: Child,
    language_code: str,
    is_correct: bool,
    completed: bool,
    hints_used: int,
    attempted_at: datetime,
) -> tuple[int, int, list[BadgeEarnedDTO]]:
    """Award effort stars, points, update level/streak/progress, and unlock eligible badges."""
    ensure_badge_catalog(db)

    # Never punish mistakes: completing an activity always earns at least 1 effort star.
    if not completed:
        stars = 0
        points = 2
    elif is_correct:
        stars = 3 if hints_used == 0 else 2
        points = 15 if hints_used == 0 else 12
    else:
        stars = 1
        points = 6

    child.total_stars += stars
    child.total_points += points

    act_date = attempted_at.astimezone(timezone.utc).date() if attempted_at.tzinfo else attempted_at.date()
    update_streak(child, act_date)

    # Update per-language aggregate progress
    prog = db.scalar(
        select(Progress).where(
            Progress.child_id == child.id,
            Progress.language_code == language_code,
        )
    )
    if prog is None:
        prog = Progress(
            child_id=child.id,
            language_code=language_code,
            total_completed=0,
            total_attempts=0,
            correct_attempts=0,
            avg_accuracy=0.0,
            current_level=1,
            daily_completed_count=0,
            daily_date=act_date,
        )
        db.add(prog)
        db.flush()

    prog.total_attempts += 1
    if is_correct:
        prog.correct_attempts += 1
    if completed:
        prog.total_completed += 1
        if prog.daily_date == act_date:
            prog.daily_completed_count += 1
        else:
            prog.daily_date = act_date
            prog.daily_completed_count = 1
    prog.avg_accuracy = round((prog.correct_attempts / prog.total_attempts) * 100.0, 1) if prog.total_attempts else 0.0

    child.current_level = compute_level(child.total_points)
    prog.current_level = child.current_level
    db.flush()

    # Check badges (backend-only & duplicate-proof via UNIQUE constraint)
    earned_ids = {
        ca.achievement_id
        for ca in db.scalars(select(ChildAchievement).where(ChildAchievement.child_id == child.id)).all()
    }

    total_completed = (
        db.scalar(
            select(func.count(Attempt.id)).where(Attempt.child_id == child.id, Attempt.completed.is_(True))
        )
        or 0
    )
    ls_completed = (
        db.scalar(
            select(func.count(Attempt.id)).where(
                Attempt.child_id == child.id,
                Attempt.game_type == "letter_sound",
                Attempt.completed.is_(True),
            )
        )
        or 0
    )
    ls_correct = (
        db.scalar(
            select(func.count(Attempt.id)).where(
                Attempt.child_id == child.id,
                Attempt.game_type == "letter_sound",
                Attempt.is_correct.is_(True),
            )
        )
        or 0
    )
    wb_completed = (
        db.scalar(
            select(func.count(Attempt.id)).where(
                Attempt.child_id == child.id,
                Attempt.game_type == "word_building",
                Attempt.completed.is_(True),
            )
        )
        or 0
    )
    ra_completed = (
        db.scalar(
            select(func.count(Attempt.id)).where(
                Attempt.child_id == child.id,
                Attempt.game_type == "read_aloud",
                Attempt.completed.is_(True),
            )
        )
        or 0
    )
    distinct_games = len(
        db.scalars(
            select(Attempt.game_type).where(Attempt.child_id == child.id, Attempt.completed.is_(True)).distinct()
        ).all()
    )

    eligible_codes: list[str] = []
    if total_completed >= 1:
        eligible_codes.append("first_step")
    if ls_completed >= 5:
        eligible_codes.append("letter_explorer")
    if ls_completed >= 5 and (ls_correct / ls_completed) >= 0.8:
        eligible_codes.append("sound_detective")
    if wb_completed >= 5:
        eligible_codes.append("word_builder")
    if ra_completed >= 5:
        eligible_codes.append("reading_star")
    if distinct_games >= 4 and child.current_level >= 3:
        eligible_codes.append("learning_champion")

    newly_earned: list[BadgeEarnedDTO] = []
    if eligible_codes:
        achievements = db.scalars(select(Achievement).where(Achievement.code.in_(eligible_codes))).all()
        for ach in achievements:
            if ach.id in earned_ids:
                continue
            ca = ChildAchievement(child_id=child.id, achievement_id=ach.id)
            try:
                with db.begin_nested():
                    db.add(ca)
                    db.flush()
                child.total_points += ach.points_bonus
                child.current_level = compute_level(child.total_points)
                prog.current_level = child.current_level
                newly_earned.append(
                    BadgeEarnedDTO(
                        code=ach.code,
                        title=ach.title,
                        description=ach.description,
                        icon_key=ach.icon_key,
                        points_bonus=ach.points_bonus,
                        awarded_at=ca.awarded_at,
                        earned=True,
                    )
                )
            except IntegrityError:
                pass

    db.flush()
    return stars, points, newly_earned
