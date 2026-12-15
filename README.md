# PUSTARA (Pustaka Nusantara)

LMS Sekolah Kesetaraan Paket A, B, dan C.

| Folder | Isi |
|---|---|
| `backend` | REST API (Laravel 11) |
| `web` | Aplikasi web (Next.js) |
| `mobile` | Aplikasi mobile (Flutter) |
| `docs` | Dokumentasi |

## Menjalankan di komputer sendiri

Yang dibutuhkan: XAMPP (PHP 8.2 ke atas), Composer, dan Node.js.

### 1. Database

Nyalakan MySQL di XAMPP, lalu buat database kosong bernama `lms_kesetaraan` lewat phpMyAdmin.
Jangan impor `lms_kesetaraan_tugas.sql`: isinya tidak lengkap, dan tabel akan dibuat pada langkah 2.

### 2. Backend

```
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

Jalankan `migrate --seed` satu kali saja.

### 3. Web

Buka terminal baru dari folder utama. Buat file `web/.env.local` yang berisi:

```
NEXT_PUBLIC_API_URL=http://localhost:8000/api
```

Lalu jalankan:

```
cd web
npm install
npm run dev
```

Buka http://localhost:3000.

### Akun demo lokal

Password semua akun: `password`

| Peran | Login |
|---|---|
| Admin | `admin@lms-kesetaraan.sch.id` |
| Guru | `G001` |
| Murid | `B2024001` |
