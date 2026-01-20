# Iris FastAPI + PostgreSQL + Docker

Aplikasi FastAPI untuk prediksi Iris dengan UI sederhana dan penyimpanan data di PostgreSQL. Project ini dirancang agar pemula bisa menjalankan aplikasi dengan perintah Makefile yang sederhana (tanpa mengetik docker compose langsung).

## Ringkasan
- Framework: FastAPI
- Database: PostgreSQL
- UI: Jinja2 templates + static assets
- Model: `app/model.pkl`
- Orkestrasi: Docker Compose (diakses via Makefile)

## Tujuan Dokumen
- Menjelaskan cara menjalankan aplikasi secara cepat dan aman.
- Menjelaskan struktur project dan alur data secara ringkas.
- Menyediakan panduan troubleshooting dan best practice dasar.

## Dokumentasi Lainnya
- [README_Docker.md](README_Docker.md)
- [README_Makefile.md](readme_makefile.md)
- [api.md](api.md)
- [sql-integration.md](sql-integration.md)

## Fitur Utama
- Login, registrasi user, dan manajemen akun (username/password).
- Prediksi Iris + riwayat prediksi per user.
- Admin otomatis dibuat saat startup.
- API JSON tersedia di `/predict`.

## Struktur Project (ringkas)
Semua source code aplikasi ada di folder `app/`.

```
iris-fastapi-docker/
├── Makefile
├── README.md
├── README_Docker.md
├── readme_makefile.md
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
- `make`
- Docker Desktop (Windows/macOS) atau Docker Engine + Compose (Linux)

Catatan:
- Anda tidak perlu install PostgreSQL lokal karena database sudah disediakan oleh container.

## Cara Menjalankan (Paling Direkomendasikan)
Jalankan dari root project.

1) Build image:
```bash
make build
```

2) Jalankan app + database:
```bash
make run
```

Akses:
- UI: `http://127.0.0.1:8000/login`
- Swagger: `http://127.0.0.1:8000/docs`

3) Hentikan container:
```bash
make stop
```

## Perintah Tambahan (Opsional)
- Lihat log container:
```bash
make logs
```

- Lihat status container:
```bash
make ps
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
1) `make run` akan menjalankan Docker Compose.
2) Service `database` menyiapkan Postgres.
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
- Data Postgres disimpan di volume Docker agar tetap ada walau container berhenti.
- Jika ingin reset total, hapus volume dengan:
```bash
docker compose down -v
```

## Model ML
Model disimpan di `app/model.pkl`. Jika retrain model:
1) Jalankan `train_model.py` (butuh Python lokal).
2) Salin hasil `model.pkl` ke `app/model.pkl`.
3) Jalankan ulang server (`make run`).

## Best Practice Dasar
- Ganti credential default sebelum deploy ke production.
- Simpan perubahan konfigurasi di `docker-compose.yaml` secara konsisten.
- Gunakan `make logs` untuk memantau error awal.
- Jangan commit data sensitif ke repo.

## Troubleshooting
- Port 8000 sudah dipakai: tutup aplikasi lain di port tersebut.
- Docker tidak jalan: pastikan Docker Engine/Desktop aktif sebelum `make run`.
- Database tidak konek: pastikan service `database` di `docker-compose.yaml` berjalan.
- Perubahan code tidak terlihat: jalankan ulang `make run`.

## FAQ Singkat
**Q: Kenapa harus pakai Docker?**
A: Agar environment konsisten di semua OS dan tidak perlu setup database manual.

**Q: Apakah bisa jalan tanpa Makefile?**
A: Bisa. Gunakan perintah `docker compose` secara manual. Detail ada di `readme_makefile.md`.

**Q: Bagaimana melihat dokumentasi API lengkap?**
A: Lihat `api.md` atau buka Swagger di `/docs`.

**Q: Apa fungsi `make build`?**
A: Membangun image Docker aplikasi berdasarkan `app/Dockerfile`.

**Q: Apa fungsi `make run`?**
A: Menjalankan container app dan database dengan `docker compose up --build`.

**Q: Apa fungsi `make stop`?**
A: Menghentikan container yang berjalan dengan `docker compose down`.

**Q: Di mana data database disimpan?**
A: Di volume Docker yang didefinisikan di `docker-compose.yaml`, jadi data tetap ada saat container berhenti.

**Q: Bagaimana reset database ke kosong?**
A: Jalankan `docker compose down -v` untuk menghapus volume database.

**Q: Bagaimana ubah kredensial database?**
A: Edit nilai env di `docker-compose.yaml` pada service `database` dan `app` agar konsisten.

**Q: Kenapa model perlu disalin ke `app/model.pkl`?**
A: Karena container hanya membawa file di folder `app/` saat build.
