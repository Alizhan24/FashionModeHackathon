"""
JWT authentication dependency for FastAPI.

Every protected endpoint receives a `CurrentUser` dataclass
resolved by decoding the `Authorization: Bearer <token>` header
and verifying it against the Supabase JWT secret.
"""

from __future__ import annotations

from dataclasses import dataclass
from enum import StrEnum
from typing import Annotated

from fastapi import Depends, HTTPException, Request, status
from jose import JWTError, jwt

from app.core.config import Settings, get_settings


class Role(StrEnum):
    CLIENT = "client"
    FRANCHISEE = "franchisee"
    PRODUCTION = "production"


@dataclass(frozen=True, slots=True)
class CurrentUser:
    """Immutable representation of the authenticated caller."""

    id: str          # auth.uid()
    role: Role
    email: str | None = None


def _extract_bearer_token(request: Request) -> str:
    """Pull the raw JWT from the Authorization header."""
    auth_header: str | None = request.headers.get("Authorization")
    if not auth_header or not auth_header.startswith("Bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing or malformed Authorization header.",
        )
    return auth_header.removeprefix("Bearer ").strip()


async def get_current_user(
    request: Request,
    settings: Annotated[Settings, Depends(get_settings)],
) -> CurrentUser:
    """Decode and validate the Supabase JWT, return `CurrentUser`.

    The `role` is expected in `app_metadata.role` — set on sign-up
    by a Supabase database trigger or admin action.
    """
    token = _extract_bearer_token(request)
    try:
        from app.core.supabase_client import get_supabase_anon_client
        supabase = get_supabase_anon_client()
        
        user_resp = supabase.auth.get_user(token)
        user = user_resp.user
        
        if not user or not user.id:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Token valid but missing user details.",
            )
            
        app_meta = user.app_metadata or {}
        user_meta = user.user_metadata or {}
        
        raw_role = app_meta.get("role", "") or user_meta.get("role", "")
        
        user_id = user.id
        email = user.email
        
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail={
                "error": "JWT Verification Failed via Supabase SDK",
                "message": str(exc),
            }
        )

    try:
        role = Role(raw_role)
    except ValueError:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Unknown role: {raw_role!r}",
        )

    return CurrentUser(
        id=user_id,
        role=role,
        email=email,
    )


def require_role(*allowed: Role):
    """Return a FastAPI dependency that restricts access to given roles.

    Usage::

        @router.get("/dashboard", dependencies=[Depends(require_role(Role.FRANCHISEE))])
    """

    async def _guard(
        user: Annotated[CurrentUser, Depends(get_current_user)],
    ) -> CurrentUser:
        if user.role not in allowed:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail=f"Access denied for role {user.role!r}.",
            )
        return user

    return _guard
