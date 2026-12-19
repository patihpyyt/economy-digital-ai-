# Supabase Auth setup

1. Copy `.env.example` to `config.env` and set `SUPABASE_URL` and
   `SUPABASE_PUBLISHABLE_KEY` from the Supabase project.
2. Set `BACKEND_API_URL` to the FastAPI server. Android emulators should use
   `http://10.0.2.2:8000`; browsers and desktop can use `http://127.0.0.1:8000`.
3. The backend allows `localhost` and `127.0.0.1` on port `5173` by default.
   Add other browser origins to backend `CORS_ORIGINS` as a JSON array.
4. Start FastAPI from `backend/`, then run Flutter web with
   `flutter run -d chrome --web-port 5173`.

For Android, set `BACKEND_API_URL=http://10.0.2.2:8000` and
`SUPABASE_AUTH_REDIRECT_URL=com.example.aplikasi_economy_digital_ai://login-callback/`.
Add the same callback URI to Supabase Auth's allowed redirect URLs. Use HTTPS
for backend URLs in production.

The app uses Supabase Auth for email/password login, registration, password
recovery email, persisted sessions, and logout. Public registration only sets
the display name; it cannot assign an admin role.

For admin access, use Supabase Dashboard to set the user's **App Metadata** to
`{"role":"superadmin","status":"active"}`. The app checks this session through
FastAPI; role checks are not trusted to the Flutter client alone. Never place a
service-role key in Flutter.

Open **Login Super Admin** from the onboarding screen. The login form checks
that the email is valid and both fields are filled before sending credentials
to Supabase Auth. FastAPI then verifies the active Super Admin role from the
access token before allowing navigation to the admin dashboard. Set
`BACKEND_API_URL` with `--dart-define` when running against a non-default
backend URL, for example:

```bash
flutter run -d chrome --dart-define=BACKEND_API_URL=http://127.0.0.1:8000
```

Email confirmation and password recovery links follow the redirect settings in
Supabase Auth. Configure the project's Site URL and allowed redirect URLs for
the environments where the app is run.
