from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import require_roles
from app.core.security import UserRole
from app.db.database import get_db
from app.models.user import User
from app.schemas.user_schema import UserResponse


router = APIRouter(prefix="/admin", tags=["superadmin"])


@router.get("/users", response_model=list[UserResponse])
def list_users(
    db: Session = Depends(get_db),
    _: User = Depends(require_roles(UserRole.SUPERADMIN)),
):
    return db.query(User).all()
