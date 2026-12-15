from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse

from app.api.v1.admin import router as admin_router
from app.api.v1.auth import router as auth_router
from app.api.v1.pembeli import router as pembeli_router
from app.api.v1.penjual import router as penjual_router
from app.core.config import settings
from app.db.supabase import SupabaseAPIError


app = FastAPI(
    title=settings.app_name,
    debug=settings.debug,
)


@app.exception_handler(SupabaseAPIError)
async def handle_supabase_error(_: Request, __: SupabaseAPIError) -> JSONResponse:
    return JSONResponse(
        status_code=502,
        content={"detail": "Supabase API request failed"},
    )


app.include_router(auth_router, prefix="/api/v1")
app.include_router(pembeli_router, prefix="/api/v1")
app.include_router(penjual_router, prefix="/api/v1")
app.include_router(admin_router, prefix="/api/v1")


@app.get("/health")
def health_check():
    return {"status": "ok"}

