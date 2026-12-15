from collections.abc import Mapping
from typing import Any

import httpx

from app.core.config import settings


class SupabaseAPIError(Exception):
    def __init__(self, status_code: int, payload: Any) -> None:
        self.status_code = status_code
        self.code = payload.get("code") if isinstance(payload, dict) else None
        if isinstance(payload, dict):
            message = (
                payload.get("msg")
                or payload.get("message")
                or payload.get("error_description")
                or payload.get("error")
            )
        else:
            message = None
        super().__init__(message or "Supabase API request failed")


def supabase_request(
    method: str,
    resource: str,
    *,
    access_token: str | None = None,
    params: Mapping[str, str] | None = None,
    payload: Mapping[str, Any] | None = None,
    prefer: str | None = None,
) -> Any:
    if not settings.supabase_url or not settings.supabase_publishable_key:
        raise RuntimeError(
            "SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must be configured"
        )

    headers = {
        "apikey": settings.supabase_publishable_key,
        "Authorization": f"Bearer {access_token or settings.supabase_publishable_key}",
    }
    if payload is not None:
        headers["Content-Type"] = "application/json"
    if prefer is not None:
        headers["Prefer"] = prefer

    try:
        response = httpx.request(
            method,
            f"{settings.supabase_url.rstrip('/')}/{resource.lstrip('/')}",
            headers=headers,
            params=params,
            json=payload,
            timeout=10.0,
        )
    except httpx.TimeoutException as exc:
        raise SupabaseAPIError(504, "Supabase request timed out") from exc
    except httpx.RequestError as exc:
        raise SupabaseAPIError(502, "Supabase is unavailable") from exc

    if not response.is_success:
        try:
            error_payload = response.json()
        except ValueError:
            error_payload = {"message": "Supabase returned an invalid error response"}
        raise SupabaseAPIError(response.status_code, error_payload)

    if not response.content:
        return None

    try:
        return response.json()
    except ValueError as exc:
        raise SupabaseAPIError(502, "Supabase returned an invalid response") from exc
