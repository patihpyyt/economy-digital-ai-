from fastapi import APIRouter, Depends

from app.api.deps import require_roles
from app.core.security import UserRole
from app.models.user import User


router = APIRouter(prefix="/pembeli", tags=["pembeli"])


@router.get("/dashboard")
def buyer_dashboard(
    current_user: User = Depends(require_roles(UserRole.PEMBELI)),
):
    return {"message": "Dashboard pembeli", "user": current_user.email}

