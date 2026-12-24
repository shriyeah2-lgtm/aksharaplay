"""Pydantic v2 schemas for auth, consents, profiles, learning, rewards, parent analytics, and sync."""

from datetime import date, datetime
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

LanguageCode = Literal["en", "ta", "hi"]
GameType = Literal["letter_sound", "word_building", "letter_tracing", "read_aloud"]


# --- Auth ---

class ParentRegisterRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    display_name: str = Field(min_length=2, max_length=80)


class ParentLoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class PasswordResetRequest(BaseModel):
    email: EmailStr


class PasswordResetConfirmRequest(BaseModel):
    email: EmailStr
    reset_token: str = Field(min_length=10, max_length=200)
    new_password: str = Field(min_length=8, max_length=128)


class ChildLoginRequest(BaseModel):
    login_code: str = Field(min_length=4, max_length=12)
    pin: str = Field(min_length=4, max_length=6)

    @field_validator("login_code")
    @classmethod
    def normalize_code(cls, v: str) -> str:
        return v.strip().upper()

    @field_validator("pin")
    @classmethod
    def numeric_pin(cls, v: str) -> str:
        v = v.strip()
        if not v.isdigit():
            raise ValueError("PIN must contain digits only.")
        return v


class ParentSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    email: str
    display_name: str
    role: str
    has_active_consent: bool = False


class ChildSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    nickname: str
    age: int
    avatar_key: str
    preferred_language_code: str
    login_code: str
    current_level: int
    daily_goal_minutes: int
    daily_goal_activities: int
    current_streak: int
    last_active_date: date | None = None
    total_stars: int
    total_points: int
    is_active: bool


class AuthTokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_at: datetime
    role: Literal["parent", "child"]
    parent: ParentSummary | None = None
    child: ChildSummary | None = None


# --- Consent & Child Profiles ---

class ConsentCreateRequest(BaseModel):
    accepted_data_policy: bool
    accepted_audio_policy: bool
    accepted_non_medical_notice: bool = True
    consent_version: str = "1.0"
    child_id: str | None = None

    @field_validator("accepted_data_policy", "accepted_audio_policy", "accepted_non_medical_notice")
    @classmethod
    def must_accept(cls, v: bool) -> bool:
        if not v:
            raise ValueError("All required consents must be accepted before proceeding.")
        return v


class ConsentResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    parent_id: str
    child_id: str | None
    consent_version: str
    accepted_data_policy: bool
    accepted_audio_policy: bool
    accepted_non_medical_notice: bool
    accepted_at: datetime
    revoked_at: datetime | None


class ChildCreateRequest(BaseModel):
    nickname: str = Field(min_length=1, max_length=40)
    age: int = Field(ge=5, le=10)
    avatar_key: str = Field(default="owl", max_length=32)
    preferred_language_code: LanguageCode = "en"
    pin: str = Field(min_length=4, max_length=6)
    daily_goal_minutes: int = Field(default=10, ge=5, le=60)
    daily_goal_activities: int = Field(default=3, ge=1, le=20)

    @field_validator("pin")
    @classmethod
    def validate_pin(cls, v: str) -> str:
        if not v.isdigit():
            raise ValueError("PIN must contain digits only.")
        return v


class ChildUpdateRequest(BaseModel):
    nickname: str | None = Field(default=None, min_length=1, max_length=40)
    age: int | None = Field(default=None, ge=5, le=10)
    avatar_key: str | None = Field(default=None, max_length=32)
    preferred_language_code: LanguageCode | None = None
    daily_goal_minutes: int | None = Field(default=None, ge=5, le=60)
    daily_goal_activities: int | None = Field(default=None, ge=1, le=20)


class ResetPinRequest(BaseModel):
    new_pin: str = Field(min_length=4, max_length=6)

    @field_validator("new_pin")
    @classmethod
    def validate_pin(cls, v: str) -> str:
        if not v.isdigit():
            raise ValueError("PIN must contain digits only.")
        return v


# --- Languages & Content ---

class LanguageResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    code: str
    name: str
    native_name: str
    font_family: str
    tts_locale: str
    stt_supported: bool
    stt_notes: str
    is_enabled: bool


class UpdateLanguageRequest(BaseModel):
    language_code: LanguageCode


class ActivityResponse(BaseModel):
    id: str
    language_code: str
    game_type: str
    skill_tag: str
    difficulty: int
    prompt_text: str
    audio_text: str
    target_answer: str
    options: list[str]
    hint_text: str
    image_key: str | None = None
    stroke_guides: list[dict[str, Any]]
    sort_order: int


# --- Attempts & Rewards ---

class AttemptCreateRequest(BaseModel):
    client_attempt_id: str = Field(min_length=8, max_length=64)
    activity_id: str
    response: dict[str, Any] = Field(default_factory=dict)
    user_answer: str = Field(default="", max_length=256)
    hints_used: int = Field(default=0, ge=0, le=20)
    duration_ms: int = Field(default=0, ge=0, le=3_600_000)
    completed: bool = True
    used_alternative_mode: bool = False
    self_checked_correct: bool | None = None
    stroke_coverage: float | None = Field(default=None, ge=0.0, le=1.0)
    attempted_at: datetime | None = None


class BadgeEarnedDTO(BaseModel):
    code: str
    title: str
    description: str
    icon_key: str
    points_bonus: int
    awarded_at: datetime | None = None
    earned: bool = True


class AttemptResultResponse(BaseModel):
    attempt_id: str
    client_attempt_id: str
    duplicate: bool = False
    is_correct: bool
    score: int
    feedback_message: str
    stars_awarded: int
    points_awarded: int
    new_total_stars: int
    new_total_points: int
    new_level: int
    new_streak: int
    adaptive_status: str
    adaptive_difficulty: int
    adaptive_reason: str
    newly_earned_badges: list[BadgeEarnedDTO] = Field(default_factory=list)


# --- Offline Sync ---

class SyncPushRequest(BaseModel):
    client_batch_id: str = Field(min_length=8, max_length=64)
    device_id: str = Field(default="android-device", max_length=64)
    attempts: list[AttemptCreateRequest] = Field(default_factory=list, max_length=200)


class SyncPushResponse(BaseModel):
    batch_id: str
    duplicate_batch: bool = False
    received_count: int
    accepted_count: int
    duplicate_count: int
    failed_count: int
    results: list[AttemptResultResponse]
    errors: list[dict[str, str]] = Field(default_factory=list)
