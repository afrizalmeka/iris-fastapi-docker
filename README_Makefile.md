# README Makefile

Dokumen ini menjelaskan cara memakai Makefile pada project ini untuk pemula. Fokusnya pada tujuan tiap langkah, alasan, dan perintah yang benar-benar ada di Makefile.

## Konsep singkat: apa itu Makefile dan manfaatnya
Makefile adalah file yang berisi kumpulan target perintah yang bisa dipanggil dengan `make <target>`. Manfaatnya:
- Menyatukan langkah kerja agar konsisten.
- Mengurangi salah ketik dan mempercepat setup.
- Memudahkan pemula mengikuti alur yang sama.

## Tanpa Makefile (manual)
Langkah manual di bawah ini setara dengan perintah yang ada di Makefile.

Prasyarat:
- Docker Desktop (Windows/macOS) atau Docker Engine + Compose (Linux).

### 1) Build image Docker
Tujuan:
- Menyusun image aplikasi berdasarkan Dockerfile.
- Memastikan dependency terpasang di dalam image.

macOS/Linux:
```bash
docker compose build
```

Windows (PowerShell):
```powershell
docker compose build
```

### 2) Menjalankan service
Tujuan:
- Menjalankan service `app` dan `database` sekaligus.
- Opsi `--build` akan rebuild image jika ada perubahan.

macOS/Linux:
```bash
docker compose up --build
```

Windows (PowerShell):
```powershell
docker compose up --build
```

### 3) Melihat log container (opsional)
Tujuan:
- Memantau log aplikasi dan database secara real-time.

macOS/Linux:
```bash
docker compose logs -f
```

Windows (PowerShell):
```powershell
docker compose logs -f
```

### 4) Melihat status container (opsional)
Tujuan:
- Mengecek status service yang sedang berjalan.

macOS/Linux:
```bash
docker compose ps
```

Windows (PowerShell):
```powershell
docker compose ps
```

### 5) Menghentikan service
Tujuan:
- Menghentikan container yang berjalan dan membersihkan resource.

macOS/Linux:
```bash
docker compose down
```

Windows (PowerShell):
```powershell
docker compose down
```

## Dengan Makefile

### Prasyarat
- `make` terpasang.
- Docker Desktop (Windows/macOS) atau Docker Engine + Compose (Linux).

### Isi Makefile (ringkas)
```make
DOCKER_COMPOSE ?= docker compose

.PHONY: build run up stop logs ps

build:
	$(DOCKER_COMPOSE) build

run: up

up:
	$(DOCKER_COMPOSE) up --build

stop:
	$(DOCKER_COMPOSE) down

logs:
	$(DOCKER_COMPOSE) logs -f

ps:
	$(DOCKER_COMPOSE) ps
```

### Penjelasan bagian-bagian Makefile
- `DOCKER_COMPOSE`: perintah Docker Compose yang dipakai (`docker compose`).
- `.PHONY`: menandai target sebagai non-file agar selalu dieksekusi.
- `run: up`: artinya `make run` akan memanggil target `up`.

### Detail tiap target

#### 1) `make build`
Perintah yang dijalankan:
- `docker compose build`

Tujuan:
- Membangun image Docker untuk aplikasi.

#### 2) `make run`
Perintah yang dijalankan:
- Memanggil target `up`.

Tujuan:
- Alias untuk `make up` agar lebih mudah diingat.

#### 3) `make up`
Perintah yang dijalankan:
- `docker compose up --build`

Tujuan:
- Menjalankan service `app` dan `database`.
- `--build` memastikan image terbaru terpakai.

#### 4) `make stop`
Perintah yang dijalankan:
- `docker compose down`

Tujuan:
- Menghentikan container yang berjalan.

#### 5) `make logs`
Perintah yang dijalankan:
- `docker compose logs -f`

Tujuan:
- Melihat log container secara real-time.

#### 6) `make ps`
Perintah yang dijalankan:
- `docker compose ps`

Tujuan:
- Melihat status container yang berjalan.

## Alur yang disarankan untuk pemula
1) `make build`
2) `make run`
3) Buka `http://127.0.0.1:8000`
4) Jika sudah selesai, jalankan `make stop`

## Cara menghentikan server
- Jalankan `make stop`.

## Troubleshooting (opsional)
- `docker: command not found`: pastikan Docker terpasang dan bisa dijalankan.
- `make: command not found`: install `make` di OS yang digunakan.
- Port 8000 sudah dipakai: tutup aplikasi lain di port tersebut.
