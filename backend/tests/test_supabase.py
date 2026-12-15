import unittest
from unittest.mock import patch

import httpx
from fastapi.security import HTTPAuthorizationCredentials

from app.api.deps import get_current_user
from app.api.v1.auth import login, register
from app.core.config import settings
from app.core.security import UserRole
from app.db.supabase import SupabaseAPIError, supabase_request
from app.schemas.user_schema import UserLogin, UserRegister


class SupabaseRequestTests(unittest.TestCase):
    def test_request_uses_user_token_and_publishable_key(self):
        response = httpx.Response(200, json=[{"id": "profile-id"}])
        with (
            patch.object(settings, "supabase_url", "https://project.supabase.co"),
            patch.object(settings, "supabase_publishable_key", "sb_publishable_test"),
            patch("app.db.supabase.httpx.request", return_value=response) as request,
        ):
            result = supabase_request(
                "GET",
                "rest/v1/profiles",
                access_token="user-access-token",
                params={"select": "id"},
            )

        self.assertEqual(result, [{"id": "profile-id"}])
        self.assertEqual(
            request.call_args.kwargs["headers"],
            {
                "apikey": "sb_publishable_test",
                "Authorization": "Bearer user-access-token",
            },
        )
        self.assertEqual(
            request.call_args.args,
            ("GET", "https://project.supabase.co/rest/v1/profiles"),
        )

    def test_failed_response_preserves_status_and_error_code(self):
        response = httpx.Response(
            401,
            json={"code": "invalid_token", "message": "Token is invalid"},
        )
        with (
            patch.object(settings, "supabase_url", "https://project.supabase.co"),
            patch.object(settings, "supabase_publishable_key", "sb_publishable_test"),
            patch("app.db.supabase.httpx.request", return_value=response),
        ):
            with self.assertRaises(SupabaseAPIError) as raised:
                supabase_request("GET", "auth/v1/user")

        self.assertEqual(raised.exception.status_code, 401)
        self.assertEqual(raised.exception.code, "invalid_token")

    def test_missing_configuration_fails_explicitly(self):
        with (
            patch.object(settings, "supabase_url", ""),
            patch.object(settings, "supabase_publishable_key", ""),
        ):
            with self.assertRaisesRegex(RuntimeError, "SUPABASE_URL"):
                supabase_request("GET", "auth/v1/user")

    def test_registration_never_assigns_superadmin(self):
        auth_user = {
            "id": "97af2609-0f47-4e8e-9f22-ec42bc43a030",
            "email": "admin@example.com",
        }
        with patch(
            "app.api.v1.auth.supabase_request", return_value=auth_user
        ) as request:
            response = register(
                UserRegister(
                    name="Admin User",
                    email="admin@example.com",
                    password="secure-password",
                    role=UserRole.SUPERADMIN,
                )
            )

        self.assertEqual(response.role, UserRole.PEMBELI)
        self.assertEqual(request.call_args.kwargs["payload"]["data"]["role"], "pembeli")

    def test_login_returns_supabase_access_token(self):
        with patch(
            "app.api.v1.auth.supabase_request",
            return_value={"access_token": "supabase-user-token"},
        ) as request:
            response = login(
                UserLogin(email="user@example.com", password="secure-password")
            )

        self.assertEqual(response.access_token, "supabase-user-token")
        self.assertEqual(request.call_args.args, ("POST", "auth/v1/token"))
        self.assertEqual(request.call_args.kwargs["params"], {"grant_type": "password"})

    def test_current_user_is_loaded_from_supabase_profile(self):
        auth_user = {"id": "97af2609-0f47-4e8e-9f22-ec42bc43a030"}
        profile = {
            "id": auth_user["id"],
            "name": "Seller",
            "email": "seller@example.com",
            "role": "penjual",
        }
        with patch(
            "app.api.deps.supabase_request",
            side_effect=[auth_user, [profile]],
        ) as request:
            user = get_current_user(
                HTTPAuthorizationCredentials(
                    scheme="Bearer",
                    credentials="supabase-user-token",
                )
            )

        self.assertEqual(str(user.id), auth_user["id"])
        self.assertEqual(user.role, UserRole.PENJUAL)
        self.assertEqual(user.access_token, "supabase-user-token")
        self.assertNotIn("access_token", user.model_dump())
        self.assertEqual(request.call_count, 2)


if __name__ == "__main__":
    unittest.main()
