"""SQLAlchemy 2.0 models for all AksharaPlay MVP tables + future teacher prep."""

import uuid
from datetime import date, datetime, timezone

from sqlalchemy import (
    Boolean,
    Date,
    DateTime,
    Float,
    ForeignKey,
    Integer,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


def utcnow() -> datetime:
    return datetime.now(timezone.utc)


def new_id() -> str:
    return str(uuid.uuid4())


class Language(Base):
    __tablename__ = "languages"

    code: Mapped[str] = mapped_column(String(8), primary_key=True)  # en, ta, hi (+ ml, te, kn later)
    name: Mapped[str] = mapped_column(String(64), nullable=False)
    native_name: Mapped[str] = mapped_column(String(64), nullable=False)
    font_family: Mapped[str] = mapped_column(String(64), nullable=False)
    tts_locale: Mapped[str] = mapped_column(String(16), nullable=False)
    stt_supported: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    stt_notes: Mapped[str] = mapped_column(Text, default="", nullable=False)
    is_enabled: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)


class Parent(Base):
    __tablename__ = "parents"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    display_name: Mapped[str] = mapped_column(String(80), nullable=False)
    role: Mapped[str] = mapped_column(String(16), default="parent", nullable=False)
    reset_token_hash: Mapped[str | None] = mapped_column(String(128), nullable=True)
    reset_expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False)

    children: Mapped[list["Child"]] = relationship(back_populates="parent", cascade="all, delete-orphan")
    consents: Mapped[list["Consent"]] = relationship(back_populates="parent", cascade="all, delete-orphan")


class Child(Base):
    __tablename__ = "children"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    parent_id: Mapped[str] = mapped_column(ForeignKey("parents.id", ondelete="CASCADE"), index=True, nullable=False)
    nickname: Mapped[str] = mapped_column(String(40), nullable=False)
    age: Mapped[int] = mapped_column(Integer, nullable=False)
    avatar_key: Mapped[str] = mapped_column(String(32), default="owl", nullable=False)
    preferred_language_code: Mapped[str] = mapped_column(ForeignKey("languages.code"), default="en", nullable=False)
    login_code: Mapped[str] = mapped_column(String(12), unique=True, index=True, nullable=False)
    pin_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    current_level: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    daily_goal_minutes: Mapped[int] = mapped_column(Integer, default=10, nullable=False)
    daily_goal_activities: Mapped[int] = mapped_column(Integer, default=3, nullable=False)
    current_streak: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    last_active_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    total_stars: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    total_points: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False)

    parent: Mapped["Parent"] = relationship(back_populates="children")
    language: Mapped["Language"] = relationship()


class Consent(Base):
    __tablename__ = "consents"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    parent_id: Mapped[str] = mapped_column(ForeignKey("parents.id", ondelete="CASCADE"), index=True, nullable=False)
    child_id: Mapped[str | None] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), nullable=True)
    consent_version: Mapped[str] = mapped_column(String(16), default="1.0", nullable=False)
    accepted_data_policy: Mapped[bool] = mapped_column(Boolean, nullable=False)
    accepted_audio_policy: Mapped[bool] = mapped_column(Boolean, nullable=False)
    accepted_non_medical_notice: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    accepted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    parent: Mapped["Parent"] = relationship(back_populates="consents")


class Activity(Base):
    __tablename__ = "activities"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    language_code: Mapped[str] = mapped_column(ForeignKey("languages.code"), index=True, nullable=False)
    game_type: Mapped[str] = mapped_column(String(32), index=True, nullable=False)
    # game_type: letter_sound | word_building | letter_tracing | read_aloud
    skill_tag: Mapped[str] = mapped_column(String(64), index=True, nullable=False)
    difficulty: Mapped[int] = mapped_column(Integer, default=1, nullable=False)  # 1, 2, 3
    prompt_text: Mapped[str] = mapped_column(Text, nullable=False)
    audio_text: Mapped[str] = mapped_column(Text, nullable=False)
    target_answer: Mapped[str] = mapped_column(String(128), nullable=False)
    options_json: Mapped[str] = mapped_column(Text, default="[]", nullable=False)
    hint_text: Mapped[str] = mapped_column(Text, default="", nullable=False)
    image_key: Mapped[str | None] = mapped_column(String(64), nullable=True)
    stroke_guides_json: Mapped[str] = mapped_column(Text, default="[]", nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_validated: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)


class Attempt(Base):
    __tablename__ = "attempts"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    client_attempt_id: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    child_id: Mapped[str] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), index=True, nullable=False)
    activity_id: Mapped[str] = mapped_column(ForeignKey("activities.id", ondelete="RESTRICT"), index=True, nullable=False)
    game_type: Mapped[str] = mapped_column(String(32), index=True, nullable=False)
    language_code: Mapped[str] = mapped_column(ForeignKey("languages.code"), index=True, nullable=False)
    difficulty: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    response_json: Mapped[str] = mapped_column(Text, default="{}", nullable=False)
    is_correct: Mapped[bool] = mapped_column(Boolean, nullable=False)
    score: Mapped[int] = mapped_column(Integer, default=0, nullable=False)  # 0-100
    hints_used: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    duration_ms: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    completed: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    used_alternative_mode: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    error_pattern: Mapped[str | None] = mapped_column(String(64), nullable=True)
    attempted_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
    synced_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)


class Progress(Base):
    __tablename__ = "progress"
    __table_args__ = (UniqueConstraint("child_id", "language_code", name="uq_progress_child_lang"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    child_id: Mapped[str] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), index=True, nullable=False)
    language_code: Mapped[str] = mapped_column(ForeignKey("languages.code"), nullable=False)
    total_completed: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    total_attempts: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    correct_attempts: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    avg_accuracy: Mapped[float] = mapped_column(Float, default=0.0, nullable=False)
    current_level: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    daily_completed_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    daily_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False)


class SkillProgress(Base):
    __tablename__ = "skill_progress"
    __table_args__ = (
        UniqueConstraint("child_id", "language_code", "game_type", name="uq_skill_child_lang_game"),
    )

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    child_id: Mapped[str] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), index=True, nullable=False)
    language_code: Mapped[str] = mapped_column(ForeignKey("languages.code"), nullable=False)
    game_type: Mapped[str] = mapped_column(String(32), nullable=False)
    attempts_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    correct_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    accuracy_window_json: Mapped[str] = mapped_column(Text, default="[]", nullable=False)
    current_difficulty: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    status_label: Mapped[str] = mapped_column(String(32), default="getting_started", nullable=False)
    recommended_action: Mapped[str] = mapped_column(Text, default="", nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, onupdate=utcnow, nullable=False)


class Achievement(Base):
    __tablename__ = "achievements"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    code: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    title: Mapped[str] = mapped_column(String(80), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    icon_key: Mapped[str] = mapped_column(String(32), nullable=False)
    criteria_json: Mapped[str] = mapped_column(Text, default="{}", nullable=False)
    points_bonus: Mapped[int] = mapped_column(Integer, default=20, nullable=False)


class ChildAchievement(Base):
    __tablename__ = "child_achievements"
    __table_args__ = (UniqueConstraint("child_id", "achievement_id", name="uq_child_achievement"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    child_id: Mapped[str] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), index=True, nullable=False)
    achievement_id: Mapped[str] = mapped_column(ForeignKey("achievements.id", ondelete="CASCADE"), nullable=False)
    awarded_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)

    achievement: Mapped["Achievement"] = relationship()


class SyncRecord(Base):
    __tablename__ = "sync_records"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    client_batch_id: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    child_id: Mapped[str] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), index=True, nullable=False)
    device_id: Mapped[str] = mapped_column(String(64), default="unknown", nullable=False)
    received_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    accepted_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    duplicate_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    status: Mapped[str] = mapped_column(String(32), default="completed", nullable=False)
    error_summary: Mapped[str] = mapped_column(Text, default="", nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)


class RevokedToken(Base):
    """Stores revoked JWT jti hashes so logout invalidates tokens server-side."""

    __tablename__ = "revoked_tokens"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    jti_hash: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    revoked_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)


# --- Future Teacher Role Prep (Schema only for MVP; UI/routes not enabled) ---

class Teacher(Base):
    __tablename__ = "teachers"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    display_name: Mapped[str] = mapped_column(String(80), nullable=False)
    role: Mapped[str] = mapped_column(String(16), default="teacher", nullable=False)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)


class TeacherChildLink(Base):
    __tablename__ = "teacher_child_links"
    __table_args__ = (UniqueConstraint("teacher_id", "child_id", name="uq_teacher_child"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_id)
    teacher_id: Mapped[str] = mapped_column(ForeignKey("teachers.id", ondelete="CASCADE"), nullable=False)
    child_id: Mapped[str] = mapped_column(ForeignKey("children.id", ondelete="CASCADE"), nullable=False)
    parent_approved: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    approved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow, nullable=False)
