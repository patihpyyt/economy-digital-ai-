from collections.abc import Callable

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from app.core.security import UserRole
from app.db.supabase import SupabaseAPIError, supabase_request
from app.models.user import User


bearer_scheme = HTTPBearer()


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
) -> User:
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Tidak dapat memvalidasi kredensial",
        headers={"WWW-Authenticate": "Bearer"},
    )

    try:
        auth_user = supabase_request(
            "GET",
            "auth/v1/user",
            access_token=credentials.credentials,
        )
    except SupabaseAPIError as exc:
        if exc.status_code in {401, 403}:
            raise credentials_exception from exc
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="Gagal memvalidasi user ke Supabase",
        ) from exc

    user_id = auth_user.get("id") if isinstance(auth_user, dict) else None
    if user_id is None:
        raise credentials_exception

    try:
        profiles = supabase_request(
            "GET",
            "rest/v1/profiles",
            access_token=credentials.credentials,
            params={
                "select": "id,name,email,role",
                "id": f"eq.{user_id}",
                "limit": "1",
            },
        )
    except SupabaseAPIError as exc:
        if exc.status_code in {401, 403}:
            raise credentials_exception from exc
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="Gagal mengambil profil user dari Supabase",
        ) from exc

    if not isinstance(profiles, list) or not profiles:
        raise credentials_exception

    profile = profiles[0]
    return User(
        id=profile["id"],
        name=profile["name"],
        email=profile["email"],
        role=profile["role"],
        access_token=credentials.credentials,
    )


def require_roles(*allowed_roles: UserRole) -> Callable:
    def role_checker(current_user: User = Depends(get_current_user)) -> User:
        if current_user.role not in allowed_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Hak akses tidak mencukupi",
            )
        return current_user

    return role_checker
