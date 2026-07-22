# Iris FastAPI + PostgreSQL + Docker

Aplikasi FastAPI untuk prediksi Iris dengan UI sederhana dan penyimpanan data di PostgreSQL. Seluruh aplikasi dijalankan menggunakan Docker Compose, sehingga bisa dijalankan dengan cara yang sama persis di **Windows, macOS, dan Linux**.

## Ringkasan
- Framework: FastAPI
- Database: PostgreSQL
- UI: Jinja2 templates + static assets
- Model: `app/model.pkl` (scikit-learn)
- Orkestrasi: Docker Compose

## Tujuan Dokumen
- Memandu peserta hands-on menyiapkan environment dari nol (install Docker) sampai aplikasi berjalan.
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
├── train_model.py
├── app/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── main.py
│   ├── requirements.txt
│   ├── model.pkl
│   ├── templates/
│   └── static/
└── source_code/   # referensi historis, tidak dipakai saat menjalankan aplikasi
```

---

## 1) Prasyarat

Yang dibutuhkan hanya **Docker** dan **Git** — tidak perlu install Python maupun PostgreSQL secara lokal, karena semuanya sudah dibungkus dalam container.

### Install Docker

Pilih sesuai sistem operasi kamu:

| OS | Yang diinstall | Link resmi |
|---|---|---|
| Windows 10/11 | Docker Desktop (butuh WSL2, biasanya otomatis diaktifkan oleh installer) | https://docs.docker.com/desktop/setup/install/windows-install/ |
| macOS (Intel atau Apple Silicon) | Docker Desktop | https://docs.docker.com/desktop/setup/install/mac-install/ |
| Linux (Ubuntu/Debian/Fedora/dll) | Docker Engine + Docker Compose plugin | https://docs.docker.com/engine/install/ |

Catatan khusus:
- **Windows**: saat instalasi Docker Desktop akan menawarkan setup WSL2 — ikuti saja instruksinya. Setelah install, restart komputer jika diminta, lalu buka Docker Desktop dan tunggu sampai statusnya "Running".
- **macOS**: setelah install, buka aplikasi Docker Desktop dari Launchpad dan tunggu ikon paus di menu bar berhenti animasi (artinya sudah siap).
- **Linux**: setelah mengikuti panduan di atas, jalankan `sudo usermod -aG docker $USER` lalu logout/login ulang supaya bisa menjalankan `docker` tanpa `sudo`. Pastikan juga plugin Compose terpasang (`docker compose version`).

### Verifikasi instalasi

Setelah Docker terpasang, cek di terminal (Windows: gunakan PowerShell atau Terminal bawaan Docker Desktop):

```bash
docker --version
docker compose version
```

Kedua perintah di atas harus menampilkan nomor versi tanpa error. Jika error "Cannot connect to the Docker daemon", berarti Docker Desktop/Engine belum berjalan — buka aplikasinya dulu (Windows/macOS) atau jalankan `sudo systemctl start docker` (Linux).

### Install Git (jika belum ada)

- Windows: https://git-scm.com/download/win
- macOS: sudah termasuk di Xcode Command Line Tools (`xcode-select --install`), atau https://git-scm.com/download/mac
- Linux: `sudo apt install git` (Debian/Ubuntu) atau setara di distro lain

Verifikasi:
```bash
git --version
```

---

## 2) Clone Repository

```bash
git clone <URL_REPO_INI>
cd iris-fastapi-docker
```

Ganti `<URL_REPO_INI>` dengan URL repo yang diberikan oleh instruktur.

---

## 3) Cara Menjalankan

Jalankan semua perintah berikut dari root project (folder `iris-fastapi-docker/`).

1) Build dan jalankan app + database (mode background):
```bash
docker compose up --build -d
```

Build pertama kali biasanya butuh beberapa menit karena mengunduh image dasar (`python:3.11-slim`, `postgres:15`) dan menginstall dependency. Build berikutnya jauh lebih cepat karena Docker meng-cache layer yang tidak berubah.

2) Akses aplikasi:
- UI: http://127.0.0.1:8000/login
- Swagger (dokumentasi API interaktif): http://127.0.0.1:8000/docs

3) Lihat log container (berguna untuk memastikan tidak ada error):
```bash
docker compose logs -f
```
Tekan `Ctrl+C` untuk keluar dari mode tail log (container tetap berjalan di background).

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

- Masuk ke shell container app (untuk debugging):
```bash
docker compose exec app bash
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
2) Service `database` menyiapkan PostgreSQL dan ditunggu sampai benar-benar siap (healthcheck).
3) Service `app` menjalankan FastAPI setelah database sehat.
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
- Data PostgreSQL disimpan di volume Docker (`postgres_data`) agar tetap ada walau container berhenti/restart.
- Jika ingin reset total (hapus semua data termasuk user dan riwayat prediksi):
```bash
docker compose down -v
```

## Model ML
Model disimpan di `app/model.pkl`. Jika ingin retrain model:

1) Butuh Python 3.11+ terpasang lokal. Buat virtual environment dan install dependency yang **sama** dengan `app` agar versi scikit-learn konsisten antara training dan serving:
```bash
python3 -m venv .venv
source .venv/bin/activate   # Windows: .venv\Scripts\activate
pip install -r app/requirements.txt
```
2) Jalankan training (menghasilkan `model.pkl` di root project):
```bash
python train_model.py
```
3) Salin hasil `model.pkl` ke `app/model.pkl`.
4) Build ulang image agar model baru ikut ter-bundle:
```bash
docker compose up --build -d
```

## Best Practice Dasar
- Ganti credential default (database & akun admin) sebelum deploy ke production.
- Simpan perubahan konfigurasi di `docker-compose.yaml` secara konsisten.
- Gunakan `docker compose logs -f` untuk memantau error awal.
- Jangan commit data sensitif (`.env`, credential asli, dll) ke repo.

## Troubleshooting

| Masalah | Solusi |
|---|---|
| `Cannot connect to the Docker daemon` | Docker Desktop/Engine belum jalan. Buka aplikasinya (Windows/macOS) atau `sudo systemctl start docker` (Linux). |
| Port 8000 sudah dipakai | Tutup aplikasi lain yang memakai port tersebut, atau ubah mapping port di `docker-compose.yaml` (mis. `"8080:8000"`), lalu akses lewat port baru. |
| Database tidak konek / app langsung exit saat start | Cek `docker compose logs database` — tunggu sampai status container `database` sehat (`docker compose ps`). Compose sudah dikonfigurasi menunggu healthcheck sebelum menjalankan `app`. |
| Perubahan code tidak terlihat | Jalankan ulang `docker compose up --build -d` (perlu rebuild karena code disalin saat build, bukan mount live). |
| Build gagal karena resolusi dependency | Pastikan koneksi internet stabil saat `docker compose up --build` (mengunduh package dari PyPI). |
| (Windows) Docker Desktop minta aktifkan WSL2/virtualization | Ikuti panduan resmi: https://learn.microsoft.com/windows/wsl/install, lalu restart komputer. |
| (macOS Apple Silicon) Build lambat/gagal | Pastikan Docker Desktop versi terbaru terpasang agar dukungan arm64 optimal. |

## FAQ Singkat
**Q: Kenapa harus pakai Docker?**
A: Agar environment konsisten di semua OS (Windows/macOS/Linux) dan tidak perlu setup Python/PostgreSQL manual.

**Q: Saya tidak punya Python di komputer, apakah tetap bisa jalan?**
A: Ya. Menjalankan aplikasi hanya butuh Docker. Python lokal hanya dibutuhkan jika ingin retrain model ML.

**Q: Bagaimana melihat dokumentasi API lengkap?**
A: Lihat [api.md](api.md) atau buka Swagger di `/docs`.

**Q: Di mana data database disimpan?**
A: Di volume Docker (`postgres_data`) yang didefinisikan di `docker-compose.yaml`, jadi data tetap ada saat container berhenti.

**Q: Bagaimana reset database ke kosong?**
A: Jalankan `docker compose down -v` untuk menghapus volume database.

**Q: Bagaimana ubah kredensial database?**
A: Edit nilai environment variable di `docker-compose.yaml` pada service `database` dan `app` agar konsisten.

**Q: Kenapa model perlu disalin ke `app/model.pkl`?**
A: Karena Docker build context untuk image `app` hanya membawa file di dalam folder `app/`.
