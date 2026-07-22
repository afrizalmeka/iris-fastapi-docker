# Iris FastAPI + PostgreSQL + Docker

Aplikasi FastAPI untuk prediksi Iris dengan UI sederhana dan penyimpanan data di PostgreSQL. Seluruh aplikasi dijalankan menggunakan Docker Compose.

## Ringkasan
- Framework: FastAPI
- Database: PostgreSQL
- UI: Jinja2 templates + static assets
- Model: `app/model.pkl`
- Orkestrasi: Docker Compose

## Tujuan Dokumen
- Menjelaskan cara menjalankan aplikasi secara cepat dan aman.
- Menjelaskan struktur project dan alur data secara ringkas.
- Menyediakan panduan troubleshooting dan best practice dasar.

## Dokumentasi Lainnya
- [README_Docker.md](README_Docker.md) — penjelasan Docker dan arsitektur container
- [api.md](api.md) — detail setiap route/API
- [sql-integration.md](sql-integration.md) — integrasi PostgreSQL (DDL, DML, alur data)

## Fitur Utama
- Login, registrasi user, dan manajemen akun (username/password).
- Prediksi Iris + riwayat prediksi per user.
- Admin otomatis dibuat saat startup.
- API JSON tersedia di `/predict`.

## Struktur Project (ringkas)
Semua source code aplikasi ada di folder `app/`.

```
iris-fastapi-docker/
├── README.md
├── README_Docker.md
├── api.md
├── sql-integration.md
├── docker-compose.yaml
├── app/
│   ├── Dockerfile
│   ├── main.py
│   ├── requirements.txt
│   ├── model.pkl
│   ├── templates/
│   └── static/
└── (file pendukung lain seperti train_model.py, source_code/)
```

## Prasyarat
- Docker Desktop (Windows/macOS) atau Docker Engine + Compose (Linux)

Catatan:
- Anda tidak perlu install PostgreSQL lokal karena database sudah disediakan oleh container.

## Cara Menjalankan

Jalankan dari root project.

1) Build dan jalankan app + database (background):
```bash
docker compose up --build -d
```

2) Akses aplikasi:
- UI: `http://127.0.0.1:8000/login`
- Swagger: `http://127.0.0.1:8000/docs`

3) Lihat log container:
```bash
docker compose logs -f
```

4) Hentikan container:
```bash
docker compose down
```

## Perintah Tambahan (Opsional)
- Lihat log service tertentu:
```bash
docker compose logs -f app
docker compose logs -f database
```

- Lihat status container:
```bash
docker compose ps
```

## Konfigurasi Database
Konfigurasi database untuk container diambil dari `docker-compose.yaml`. Jika perlu mengubah kredensial, edit nilai berikut:
- `DB_HOST`
- `DB_PORT`
- `DB_USER`
- `DB_PASSWORD`
- `DB_NAME`

Pastikan nilai di `docker-compose.yaml` konsisten antara service `app` dan `database`.

## Alur Aplikasi (Ringkas)
1) `docker compose up --build` menjalankan Docker Compose.
2) Service `database` menyiapkan PostgreSQL.
3) Service `app` menjalankan FastAPI.
4) Saat startup, `init_db()` membuat tabel jika belum ada.
5) Admin default disiapkan otomatis.
6) UI dan API siap digunakan.

## Akun Default
Admin otomatis dibuat saat startup:
- username: `admin`
- password: `admin`

## API JSON
`POST /predict`

Request:
```json
{
  "sepal_length": 5.1,
  "sepal_width": 3.5,
  "petal_length": 1.4,
  "petal_width": 0.2
}
```

Response:
```json
{"status":"success","prediction":0,"label":"Iris-setosa"}
```

## Data dan Persistensi
- Data PostgreSQL disimpan di volume Docker agar tetap ada walau container berhenti.
- Jika ingin reset total, hapus volume dengan:
```bash
docker compose down -v
```

## Model ML
Model disimpan di `app/model.pkl`. Jika retrain model:
1) Buat virtual environment lokal dan install dependency yang sama dengan `app` agar versi scikit-learn konsisten antara training dan serving:
```bash
python3 -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r app/requirements.txt
```
2) Jalankan `python train_model.py` (menghasilkan `model.pkl` di root project).
3) Salin hasil `model.pkl` ke `app/model.pkl`.
4) Build ulang image: `docker compose up --build`.

## Best Practice Dasar
- Ganti credential default sebelum deploy ke production.
- Simpan perubahan konfigurasi di `docker-compose.yaml` secara konsisten.
- Gunakan `docker compose logs -f` untuk memantau error awal.
- Jangan commit data sensitif ke repo.

## Troubleshooting
- Port 8000 sudah dipakai: tutup aplikasi lain di port tersebut.
- Docker tidak jalan: pastikan Docker Engine/Desktop aktif.
- Database tidak konek: pastikan service `database` di `docker-compose.yaml` berjalan.
- Perubahan code tidak terlihat: jalankan ulang `docker compose up --build`.

## FAQ Singkat
**Q: Kenapa harus pakai Docker?**
A: Agar environment konsisten di semua OS dan tidak perlu setup database manual.

**Q: Bagaimana melihat dokumentasi API lengkap?**
A: Lihat `api.md` atau buka Swagger di `/docs`.

**Q: Di mana data database disimpan?**
A: Di volume Docker yang didefinisikan di `docker-compose.yaml`, jadi data tetap ada saat container berhenti.

**Q: Bagaimana reset database ke kosong?**
A: Jalankan `docker compose down -v` untuk menghapus volume database.

**Q: Bagaimana ubah kredensial database?**
A: Edit nilai env di `docker-compose.yaml` pada service `database` dan `app` agar konsisten.

**Q: Kenapa model perlu disalin ke `app/model.pkl`?**
A: Karena container hanya membawa file di folder `app/` saat build.
