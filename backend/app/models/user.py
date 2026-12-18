from uuid import UUID

from pydantic import BaseModel, Field

from app.core.security import UserRole


class User(BaseModel):
    id: UUID
    name: str
    email: str
    role: UserRole
    access_token: str = Field(repr=False, exclude=True)
