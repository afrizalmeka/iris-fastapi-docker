# README_Docker.md

Dokumen ini dibuat khusus untuk materi coding Docker. Isinya menjelaskan peran Docker pada aplikasi ini, file-file yang terlibat, alur jalan aplikasi, serta best practice yang relevan.

## Tujuan
- Menjalankan aplikasi Iris Prediction App secara konsisten di Windows, Linux, dan macOS.
- Mengisolasi dependency aplikasi dan database agar mudah direplikasi.
- Menyediakan fondasi arsitektur multi-service (app + database) dengan Docker Compose.

## Gambaran Arsitektur
Aplikasi ini terdiri dari dua service utama:
- `app`: FastAPI + model ML + UI (templates/static).
- `database`: PostgreSQL untuk menyimpan user dan riwayat prediksi.

Diagram alur sederhana:

```
[Browser] -> http://localhost:8000 -> [app: FastAPI]
                                     |
                                     v
                              [database: Postgres]
```

Kedua service berjalan di network default milik Docker Compose, sehingga `app` dapat mengakses database menggunakan hostname `database` (DNS dari Compose).

## Struktur Project
Folder `app/` adalah build context yang digunakan Docker untuk membuat image aplikasi.

```
iris-fastapi-docker/
├── docker-compose.yaml
├── README.md
├── README_Docker.md
├── api.md
├── sql-integration.md
├── app/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── main.py
│   ├── requirements.txt
│   ├── model.pkl
│   ├── templates/
│   └── static/
└── (file pendukung lain seperti train_model.py, source_code/)
```

## Peran Docker di Aplikasi Ini
- Menentukan image dan runtime environment aplikasi (`app/Dockerfile`).
- Menjalankan Postgres sebagai service terpisah (`docker-compose.yaml`).
- Menghubungkan app ke database tanpa konfigurasi manual di host.
- Menyimpan data database secara persisten lewat named volume.

## Penjelasan File Docker

### 1) `app/Dockerfile`
Dockerfile mendefinisikan cara build image aplikasi:
- Base image: `python:3.11-slim`.
- `WORKDIR /app` agar semua perintah berjalan di folder aplikasi.
- `COPY requirements.txt` lalu `pip install` untuk memanfaatkan layer caching.
- `COPY . .` menyalin source code, templates, static, dan model (file yang cocok dengan `.dockerignore` dikecualikan, mis. `__pycache__`, `.venv`, `.DS_Store`).
- `CMD` menjalankan uvicorn di `0.0.0.0:8000`.

Implikasi:
- Perubahan pada kode tidak memaksa reinstall dependency selama `requirements.txt` tidak berubah.
- Container bisa berjalan di OS apa pun yang mendukung Docker.

### 2) `docker-compose.yaml`
File ini mengorkestrasi 2 service:
- `database` (PostgreSQL 15)
- `app` (FastAPI)

Hal penting yang sudah dikonfigurasi:
- Environment Postgres (`POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`).
- Volume `postgres_data` untuk menyimpan data database secara persisten.
- `healthcheck` pada service `database` (`pg_isready`) agar Compose tahu kapan Postgres benar-benar siap menerima koneksi, bukan sekadar container-nya sudah start.
- `depends_on: database: condition: service_healthy` pada service `app`, sehingga `app` baru dijalankan setelah `database` lolos healthcheck.
- `restart: always` untuk ketahanan dasar saat container crash atau host restart.

### 3) `app/requirements.txt`
Berisi dependency aplikasi dengan versi yang **dikunci** (`==`), bukan tanpa versi. Ini penting agar build tetap konsisten dari waktu ke waktu — dependency tanpa pin pernah menyebabkan build tiba-tiba gagal karena rilis baru yang breaking (mis. perubahan signature `TemplateResponse` di Starlette). Pastikan `psycopg2-binary` ada untuk koneksi ke PostgreSQL.

### 4) `app/main.py`
Bagian penting terkait Docker/Postgres:
- Koneksi DB menggunakan env vars: `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`.
- Inisialisasi tabel via `init_db()` saat startup.
- Host DB default untuk Docker Compose adalah `database`.

## Environment Variables
Variabel yang dipakai oleh aplikasi:

| Variabel       | Contoh Value        | Keterangan                     |
|--------------|---------------------|--------------------------------|
| DB_HOST      | database            | Host Postgres (service name)   |
| DB_PORT      | 5432                | Port Postgres                  |
| DB_USER      | iris_user           | User database                  |
| DB_PASSWORD  | iris_password       | Password database              |
| DB_NAME      | iris_db             | Nama database                  |
| SESSION_SECRET | ganti-ini         | Secret untuk session cookie    |

Best practice: simpan nilai-nilai sensitif di `.env` dan referensikan dari `docker-compose.yaml`.

## Cara Menjalankan

Build dan start semua service (background):

```bash
docker compose up --build -d
```

Lihat log container:

```bash
docker compose logs -f
```

Stop service:

```bash
docker compose down
```

Hapus volume untuk reset data:

```bash
docker compose down -v
```

## Alur Startup Aplikasi
1) `docker compose up` membuat network dan volume.
2) `database` menjalankan Postgres dan membuat database `iris_db`, lalu Compose menunggu healthcheck (`pg_isready`) lolos.
3) Setelah `database` sehat, `app` baru dijalankan.
4) `app` menjalankan FastAPI. Saat startup, `init_db()` membuat tabel jika belum ada.
5) Admin default dibuat jika belum ada.
6) UI dan API siap diakses.

Catatan: healthcheck mengurangi kemungkinan race condition saat startup, tapi bukan jaminan mutlak (mis. Postgres bisa restart sesaat setelah healthy). Untuk beban produksi, tetap disarankan menambahkan retry/backoff pada koneksi DB di sisi aplikasi.

## Data Persistence dan Backup
Postgres menyimpan data di named volume `postgres_data`. Volume ini tidak terhapus saat container dihapus biasa.

Backup database (contoh):

```bash
docker compose exec database pg_dump -U iris_user iris_db > backup.sql
```

Restore database (contoh):

```bash
docker compose exec -T database psql -U iris_user iris_db < backup.sql
```

## Best Practice (Rekomendasi)
- Ganti semua default credentials (`DB_USER`, `DB_PASSWORD`, `SESSION_SECRET`).
- Gunakan file `.env` untuk konfigurasi dan jangan commit file berisi secret.
- Untuk produksi, gunakan server process manager (mis. gunicorn + uvicorn workers).
- Batasi resource container (`cpus`, `mem_limit`) sesuai kebutuhan.
- Simpan backup berkala untuk data Postgres.
- Gunakan reverse proxy (Nginx/Traefik) jika butuh TLS dan routing.

Sudah diterapkan di repo ini (bukan lagi sekadar rekomendasi):
- `healthcheck` pada `database` + `depends_on: condition: service_healthy` agar startup lebih robust.
- Pinning versi seluruh dependency Python di `app/requirements.txt` agar build konsisten dari waktu ke waktu.
- `.dockerignore` agar file yang tidak relevan (`__pycache__`, `.venv`, dll) tidak ikut masuk ke image.

## Troubleshooting
- Port 8000 sudah dipakai: ubah mapping di `docker-compose.yaml` (mis. `8001:8000`).
- App gagal connect ke DB di awal: cek `docker compose logs database` — Compose sudah menunggu healthcheck, tapi jika masih gagal coba `docker compose restart app`.
- Data tidak tersimpan: pastikan volume `postgres_data` tidak terhapus.
- Perubahan code tidak muncul: pastikan image dibuild ulang (`docker compose up --build`).

## FAQ
**Q: Kenapa semua source code ada di folder `app/`?**
A: `app/` adalah build context untuk Docker, jadi semua yang dibutuhkan runtime harus ada di sana agar image bisa dibangun secara konsisten.

**Q: Bagaimana mengubah kredensial database?**
A: Edit `docker-compose.yaml` atau gunakan file `.env` lalu update value `DB_USER`, `DB_PASSWORD`, dan `DB_NAME`.

**Q: Bagaimana menjalankan di Windows/Linux/macOS?**
A: Gunakan Docker Desktop (Windows/macOS) atau Docker Engine + Compose (Linux), lalu jalankan perintah yang sama: `docker compose up --build`.

**Q: Kenapa pakai PostgreSQL, bukan SQLite?**
A: PostgreSQL lebih cocok untuk multi-user, concurrency, dan skalabilitas; SQLite bagus untuk lokal tapi kurang ideal untuk deployment.

**Q: Kenapa `app` kadang gagal connect ke DB saat start?**
A: Sudah ditangani lewat `healthcheck` pada service `database` (`pg_isready`) dan `depends_on: condition: service_healthy` pada `app`, jadi `app` baru start setelah Postgres benar-benar siap menerima koneksi.

**Q: Bagaimana melihat log aplikasi atau database?**
A: Jalankan `docker compose logs -f app` atau `docker compose logs -f database`.

**Q: Bagaimana rebuild image tanpa menghapus data?**
A: Gunakan `docker compose up --build`. Data tetap aman di volume `postgres_data`.

**Q: Bagaimana reset database ke kondisi kosong?**
A: Jalankan `docker compose down -v` untuk menghapus volume dan data.

**Q: Bagaimana akses Postgres dari host/local tools?**
A: Tambahkan port mapping di service database, mis. `ports: ["5432:5432"]`, lalu konek ke `localhost:5432`.

**Q: Kenapa `depends_on` biasa tidak cukup untuk urutan startup?**
A: Secara default Compose hanya memastikan urutan *start*, bukan *readiness*. Di repo ini sudah diatasi dengan `healthcheck` pada `database` dan `depends_on: condition: service_healthy` pada `app`.

**Q: Bagaimana update model ML?**
A: Ganti `app/model.pkl`, lalu rebuild image: `docker compose up --build`.

**Q: Bisa pakai mode development dengan auto-reload?**
A: Bisa, pakai bind mount ke `app/` dan jalankan uvicorn dengan `--reload`. Jangan dipakai di production.

**Q: Apa beda `docker compose` vs `docker-compose`?**
A: `docker compose` adalah plugin resmi baru, `docker-compose` adalah versi legacy. Keduanya bisa bekerja.

**Q: Apakah setup ini siap production?**
A: Perlu hardening: ganti secret default, gunakan reverse proxy + TLS, jalankan gunicorn/uvicorn workers, dan atur resource limit.

**Q: Bagaimana backup/restore database?**
A: Gunakan `pg_dump` dan `psql` seperti contoh di bagian Backup/Restore pada dokumen ini.
