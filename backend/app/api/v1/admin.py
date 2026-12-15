from fastapi import APIRouter, Depends

from app.api.deps import require_roles
from app.core.security import UserRole
from app.db.supabase import supabase_request
from app.models.user import User
from app.schemas.user_schema import UserResponse


router = APIRouter(prefix="/admin", tags=["superadmin"])


@router.get("/users", response_model=list[UserResponse])
def list_users(
    current_user: User = Depends(require_roles(UserRole.SUPERADMIN)),
):
    return supabase_request(
        "GET",
        "rest/v1/profiles",
        access_token=current_user.access_token,
        params={"select": "id,name,email,role", "order": "created_at.desc"},
    )
