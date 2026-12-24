"""Password/PIN hashing (Argon2id), JWT tokens, and secure code generators."""

import hashlib
import secrets
import string
from datetime import datetime, timedelta, timezone
from typing import Any

from argon2 import PasswordHasher
from argon2.exceptions import InvalidHashError, VerifyMismatchError
from jose import JWTError, jwt

from app.core.config import get_settings

_ph = PasswordHasher()


def hash_secret(plain: str) -> str:
    """Hash a password or child PIN with Argon2id."""
    return _ph.hash(plain)


def verify_secret(plain: str, hashed: str) -> bool:
    """Verify a password or PIN against an Argon2id hash."""
    try:
        return _ph.verify(hashed, plain)
    except (VerifyMismatchError, InvalidHashError, ValueError):
        return False


def hash_token(token: str) -> str:
    """SHA-256 hash used for storing reset tokens or revoked JWT jti values."""
    return hashlib.sha256(token.encode("utf-8")).hexdigest()


def generate_login_code(length: int = 6) -> str:
    """Generate a child-friendly uppercase login code avoiding ambiguous characters (0/O, 1/I/L)."""
    alphabet = "ABCDEFGHJKMNPQRSTUVWXYZ23456789"
    return "".join(secrets.choice(alphabet) for _ in range(length))


def generate_reset_token() -> str:
    return secrets.token_urlsafe(32)


def generate_pin(length: int = 4) -> str:
    return "".join(secrets.choice(string.digits) for _ in range(length))


def create_access_token(
    subject: str,
    role: str,
    extra_claims: dict[str, Any] | None = None,
    expires_minutes: int | None = None,
) -> tuple[str, str, datetime]:
    """Create a signed JWT and return (token, jti, expires_at)."""
    settings = get_settings()
    now = datetime.now(timezone.utc)
    ttl = expires_minutes if expires_minutes is not None else settings.JWT_ACCESS_TOKEN_EXPIRE_MINUTES
    exp = now + timedelta(minutes=ttl)
    jti = secrets.token_urlsafe(16)

    payload: dict[str, Any] = {
        "sub": subject,
        "role": role,
        "jti": jti,
        "iat": int(now.timestamp()),
        "exp": int(exp.timestamp()),
    }
    if extra_claims:
        payload.update(extra_claims)

    token = jwt.encode(payload, settings.JWT_SECRET_KEY, algorithm=settings.JWT_ALGORITHM)
    return token, jti, exp


def decode_access_token(token: str) -> dict[str, Any]:
    """Decode and validate a JWT. Raises JWTError if invalid or expired."""
    settings = get_settings()
    return jwt.decode(token, settings.JWT_SECRET_KEY, algorithms=[settings.JWT_ALGORITHM])


__all__ = [
    "JWTError",
    "hash_secret",
    "verify_secret",
    "hash_token",
    "generate_login_code",
    "generate_reset_token",
    "generate_pin",
    "create_access_token",
    "decode_access_token",
]
