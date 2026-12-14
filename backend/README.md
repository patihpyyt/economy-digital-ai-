# Economy Digital Backend

Backend FastAPI untuk aplikasi Economy Digital dengan autentikasi JWT dan pembatasan akses berbasis peran.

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
    │   ├── database.py
    │   └── base.py
    ├── models/
    │   ├── user.py
    │   ├── product.py
    │   └── order.py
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
- `app/core/security.py`: Hash password, verifikasi password, pembuatan JWT, dan enum peran.
- `app/db/database.py`: Membuat engine database, session SQLAlchemy, dan dependency sesi.
- `app/db/base.py`: Tempat menghubungkan semua model agar SQLAlchemy dapat membuat tabel.
- `app/models/`: Model tabel database untuk pengguna, produk, dan pesanan.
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
