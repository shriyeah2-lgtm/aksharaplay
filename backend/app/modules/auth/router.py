"""Authentication router for Parent & Child login, logout, and password recovery."""

from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.config import get_settings
from app.core.database import get_db
from app.core.deps import bearer_scheme, get_token_payload
from app.core.security import (
    create_access_token,
    generate_reset_token,
    hash_secret,
    hash_token,
    verify_secret,
)
from app.models.entities import Child, Consent, Parent, RevokedToken
from app.schemas.dto import (
    AuthTokenResponse,
    ChildLoginRequest,
    ChildSummary,
    ParentLoginRequest,
    ParentRegisterRequest,
    ParentSummary,
    PasswordResetConfirmRequest,
    PasswordResetRequest,
)

router = APIRouter(prefix="/auth", tags=["Authentication"])


def _has_active_consent(db: Session, parent_id: str) -> bool:
    consent = db.scalar(
        select(Consent).where(
            Consent.parent_id == parent_id,
            Consent.revoked_at.is_(None),
        )
    )
    return consent is not None


@router.post("/parent/register", response_model=AuthTokenResponse, status_code=status.HTTP_201_CREATED)
def register_parent(payload: ParentRegisterRequest, db: Session = Depends(get_db)) -> AuthTokenResponse:
    email = payload.email.lower().strip()
    existing = db.scalar(select(Parent).where(Parent.email == email))
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail={"code": "email_exists", "message": "An account with this email already exists."},
        )

    parent = Parent(
        email=email,
        password_hash=hash_secret(payload.password),
        display_name=payload.display_name.strip(),
        role="parent",
    )
    db.add(parent)
    db.commit()
    db.refresh(parent)

    token, _jti, exp = create_access_token(subject=parent.id, role="parent")
    return AuthTokenResponse(
        access_token=token,
        expires_at=exp,
        role="parent",
        parent=ParentSummary(
            id=parent.id,
            email=parent.email,
            display_name=parent.display_name,
            role=parent.role,
            has_active_consent=False,
        ),
    )


@router.post("/parent/login", response_model=AuthTokenResponse)
def login_parent(payload: ParentLoginRequest, db: Session = Depends(get_db)) -> AuthTokenResponse:
    email = payload.email.lower().strip()
    parent = db.scalar(select(Parent).where(Parent.email == email))
    if parent is None or not verify_secret(payload.password, parent.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"code": "invalid_credentials", "message": "Incorrect email or password."},
        )

    token, _jti, exp = create_access_token(subject=parent.id, role="parent")
    return AuthTokenResponse(
        access_token=token,
        expires_at=exp,
        role="parent",
        parent=ParentSummary(
            id=parent.id,
            email=parent.email,
            display_name=parent.display_name,
            role=parent.role,
            has_active_consent=_has_active_consent(db, parent.id),
        ),
    )


@router.post("/parent/logout")
def logout(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    payload: dict = Depends(get_token_payload),
    db: Session = Depends(get_db),
) -> dict:
    jti = payload.get("jti")
    exp_ts = payload.get("exp")
    if jti and credentials:
        expires_at = datetime.fromtimestamp(exp_ts, tz=timezone.utc) if exp_ts else datetime.now(timezone.utc) + timedelta(days=1)
        jti_h = hash_token(jti)
        if db.scalar(select(RevokedToken).where(RevokedToken.jti_hash == jti_h)) is None:
            db.add(RevokedToken(jti_hash=jti_h, expires_at=expires_at))
            db.commit()
    return {"message": "Signed out successfully."}


@router.post("/parent/password-reset/request")
def request_password_reset(payload: PasswordResetRequest, db: Session = Depends(get_db)) -> dict:
    settings = get_settings()
    email = payload.email.lower().strip()
    parent = db.scalar(select(Parent).where(Parent.email == email))
    response: dict = {
        "message": "If an account exists for that email, a password reset instruction has been prepared.",
        "email_sent": False,
    }
    if parent is not None:
        raw_token = generate_reset_token()
        parent.reset_token_hash = hash_token(raw_token)
        parent.reset_expires_at = datetime.now(timezone.utc) + timedelta(minutes=30)
        db.commit()
        if settings.PASSWORD_RESET_DEV_MODE:
            response["dev_reset_token"] = raw_token
            response["note"] = "Local MVP dev mode: SMTP is not configured, so the token is returned here for testing."
    return response


@router.post("/parent/password-reset/confirm")
def confirm_password_reset(payload: PasswordResetConfirmRequest, db: Session = Depends(get_db)) -> dict:
    email = payload.email.lower().strip()
    parent = db.scalar(select(Parent).where(Parent.email == email))
    if parent is None or not parent.reset_token_hash or not parent.reset_expires_at:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "invalid_reset_token", "message": "Invalid or expired reset token."},
        )
    now = datetime.now(timezone.utc)
    expires = parent.reset_expires_at
    if expires.tzinfo is None:
        expires = expires.replace(tzinfo=timezone.utc)
    if expires < now or parent.reset_token_hash != hash_token(payload.reset_token):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail={"code": "invalid_reset_token", "message": "Invalid or expired reset token."},
        )

    parent.password_hash = hash_secret(payload.new_password)
    parent.reset_token_hash = None
    parent.reset_expires_at = None
    db.commit()
    return {"message": "Password updated successfully. Please log in."}


@router.post("/child/login", response_model=AuthTokenResponse)
def login_child(payload: ChildLoginRequest, db: Session = Depends(get_db)) -> AuthTokenResponse:
    child = db.scalar(
        select(Child).where(
            Child.login_code == payload.login_code.upper(),
            Child.is_active.is_(True),
        )
    )
    if child is None or not verify_secret(payload.pin, child.pin_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"code": "invalid_child_credentials", "message": "Code or PIN did not match. Ask a grown-up for help."},
        )

    token, _jti, exp = create_access_token(
        subject=child.id,
        role="child",
        extra_claims={"parent_id": child.parent_id},
    )
    return AuthTokenResponse(
        access_token=token,
        expires_at=exp,
        role="child",
        child=ChildSummary.model_validate(child),
    )
