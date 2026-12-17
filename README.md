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

Cukup nyalakan MySQL di XAMPP. Database tidak perlu dibuat manual dan tidak ada file `.sql` yang perlu diimpor.
Database, tabel, dan akun demo dibuat otomatis pada langkah 2.

### 2. Backend

```
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan serve
```

Saat `migrate --seed` bertanya `Would you like to create it?`, pilih **Yes**.
Jalankan perintah ini satu kali saja.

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
