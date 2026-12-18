# Economy Digital Backend

Backend FastAPI untuk aplikasi Economy Digital dengan Supabase Auth dan pembatasan akses berbasis peran.

## Struktur

```text
backend/
├── venv/
├── .env.example
├── requirements.txt
└── app/
    ├── main.py
    ├── core/
    │   ├── config.py
    │   └── security.py
    ├── db/
    │   └── supabase.py
    ├── models/
    │   └── user.py
    ├── schemas/
    │   ├── user_schema.py
    │   └── product_schema.py
    └── api/
        ├── deps.py
        └── v1/
            ├── auth.py
            ├── pembeli.py
            ├── penjual.py
            └── admin.py
```

## Penjelasan folder

- `app/main.py`: Entry point FastAPI dan tempat semua router API digabungkan.
- `app/core/config.py`: Membaca konfigurasi dari environment atau file `.env`.
- `app/core/security.py`: Enum peran pengguna.
- `app/db/supabase.py`: Penghubung Supabase Auth dan Data API.
- `app/models/`: Model data pengguna.
- `app/schemas/`: Schema Pydantic untuk validasi request dan respons API.
- `app/api/deps.py`: Dependency autentikasi JWT dan pemeriksaan hak akses RBAC.
- `app/api/v1/auth.py`: Endpoint register, login, dan pembuatan token.
- `app/api/v1/pembeli.py`: Endpoint khusus peran pembeli.
- `app/api/v1/penjual.py`: Endpoint pengelolaan produk milik penjual.
- `app/api/v1/admin.py`: Endpoint pengelolaan data khusus superadmin.

## Menjalankan

```bash
cd backend
cp .env.example .env
source venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Dokumentasi Swagger tersedia di `http://127.0.0.1:8000/docs`.

## Supabase Auth dan Data API

Backend memakai Supabase Auth untuk register/login dan Supabase Data API untuk
profil, produk, serta pesanan. Salin `.env.example` menjadi `.env`. Konfigurasi
memakai Project URL dan publishable key; jangan gunakan `service_role` key.
Access token hasil login diteruskan ke Data API agar kebijakan RLS diterapkan
untuk setiap user.

Sebelum menjalankan backend, buka **Supabase Dashboard > SQL Editor**, lalu
jalankan isi [`supabase/schema.sql`](./supabase/schema.sql). Script membuat
tabel profil/produk/pesanan, RLS, dan trigger profil saat akun Auth didaftarkan.
Pastikan schema `public` tersedia di pengaturan Data API.

Pendaftaran publik hanya dapat membuat peran pembeli atau penjual. Untuk
menjadikan akun admin, daftarkan akun terlebih dahulu lalu ubah rolenya secara
manual di SQL Editor:

```sql
update public.profiles
set role = 'superadmin'
where email = 'email-admin-anda@example.com';
```

Jika konfirmasi email diaktifkan pada Supabase Auth, user perlu mengonfirmasi
email sebelum login. Password dikelola oleh Supabase Auth dan tidak disimpan
di tabel profil.
