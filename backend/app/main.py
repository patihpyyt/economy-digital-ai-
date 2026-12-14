from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.v1.admin import router as admin_router
from app.api.v1.auth import router as auth_router
from app.api.v1.pembeli import router as pembeli_router
from app.api.v1.penjual import router as penjual_router
from app.core.config import settings
from app.db.database import Base, engine
from app.db import base as _base


@asynccontextmanager
async def lifespan(_: FastAPI):
    Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(
    title=settings.app_name,
    debug=settings.debug,
    lifespan=lifespan,
)

app.include_router(auth_router, prefix="/api/v1")
app.include_router(pembeli_router, prefix="/api/v1")
app.include_router(penjual_router, prefix="/api/v1")
app.include_router(admin_router, prefix="/api/v1")


@app.get("/health")
def health_check():
    return {"status": "ok"}

