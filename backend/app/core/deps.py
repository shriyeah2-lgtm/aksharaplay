"""Authentication, RBAC, and strict parent-child ownership dependencies."""

from typing import Any

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import JWTError, decode_access_token, hash_token
from app.models.entities import Child, Parent, RevokedToken

bearer_scheme = HTTPBearer(auto_error=False)


def get_token_payload(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> dict[str, Any]:
    if not credentials or credentials.scheme.lower() != "bearer":
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"code": "missing_token", "message": "Authentication token required."},
        )
    try:
        payload = decode_access_token(credentials.credentials)
    except JWTError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"code": "invalid_token", "message": "Token is invalid or expired."},
        )

    jti = payload.get("jti")
    if jti:
        revoked = db.scalar(select(RevokedToken).where(RevokedToken.jti_hash == hash_token(jti)))
        if revoked is not None:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail={"code": "revoked_token", "message": "Token has been signed out."},
            )
    return payload


def get_current_parent(
    payload: dict[str, Any] = Depends(get_token_payload),
    db: Session = Depends(get_db),
) -> Parent:
    if payload.get("role") != "parent":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "forbidden", "message": "Parent access required."},
        )
    parent = db.get(Parent, payload.get("sub"))
    if parent is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"code": "account_not_found", "message": "Parent account not found."},
        )
    return parent


def get_current_child(
    payload: dict[str, Any] = Depends(get_token_payload),
    db: Session = Depends(get_db),
) -> Child:
    if payload.get("role") != "child":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail={"code": "forbidden", "message": "Child access required."},
        )
    child = db.get(Child, payload.get("sub"))
    if child is None or not child.is_active:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={"code": "account_not_found", "message": "Child profile not found or inactive."},
        )
    return child


def verify_parent_owns_child(child_id: str, parent: Parent, db: Session) -> Child:
    """Strictly verify ownership on every parent request involving a child."""
    child = db.get(Child, child_id)
    if child is None or child.parent_id != parent.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"code": "child_not_found", "message": "Child profile not found."},
        )
    return child
