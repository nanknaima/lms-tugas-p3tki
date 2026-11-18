# Panduan Deployment

## 1. Backend (Laravel API)

### Opsi rekomendasi: VPS/Cloud (DigitalOcean, AWS Lightsail, Biznet Gio, dsb.)

```bash
# Di server (Ubuntu 22.04 contoh):
sudo apt update && sudo apt install -y php8.2-fpm php8.2-cli php8.2-mbstring php8.2-xml \
  php8.2-mysql php8.2-redis nginx mysql-server redis-server composer

git clone <repo-backend> /var/www/lms-api
cd /var/www/lms-api
composer install --optimize-autoloader --no-dev
cp .env.example .env   # isi DB_*, REDIS_*, AWS_*, MAIL_*, dsb.
php artisan key:generate
php artisan migrate --force --seed
php artisan storage:link
php artisan config:cache && php artisan route:cache && php artisan view:cache
```

**Nginx** (`/etc/nginx/sites-available/lms-api`):

```nginx
server {
    listen 80;
    server_name api.lms-kesetaraan.sch.id;
    root /var/www/lms-api/public;

    index index.php;
    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }
    location ~ \.php$ {
        fastcgi_pass unix:/run/php/php8.2-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
    }
}
```

Lalu aktifkan HTTPS dengan Certbot (`certbot --nginx -d api.lms-kesetaraan.sch.id`).

**Queue worker & scheduler (WAJIB untuk reminder pertemuan online & export)** — pakai Supervisor:

```ini
; /etc/supervisor/conf.d/lms-queue.conf
[program:lms-queue]
command=php /var/www/lms-api/artisan queue:work --sleep=3 --tries=3
autostart=true
autorestart=true
numprocs=2
user=www-data
```

Scheduler via crontab (`crontab -e` user `www-data`):

```
* * * * * cd /var/www/lms-api && php artisan schedule:run >> /dev/null 2>&1
```

### Alternatif: Vercel untuk API Laravel

Atur **Root Directory** project backend ke `backend` (atau root repo backend jika
repo API terpisah), lalu deploy dengan runtime PHP yang sudah dikonfigurasi di
`backend/vercel.json`. Isi environment variables Vercel untuk Production:

- `APP_ENV=production`, `APP_DEBUG=false`, `APP_KEY` (hasil `php artisan key:generate`),
  dan `APP_URL=https://lms-kesetaraan-api.vercel.app`.
- `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, `DB_USERNAME`, dan
  `DB_PASSWORD` sesuai kredensial koneksi TiDB Cloud. Jangan memakai alamat host
  `localhost` untuk database terkelola.
- Koneksi MySQL memakai TLS dan memverifikasi sertifikat server. `DB_SSL_CA`
  opsional; secara default konfigurasi memakai sertifikat ISRG Root X1 yang
  disertakan di `backend/config/cancert.pem`. Jika penyedia database memberi CA
  khusus, sertakan file CA tersebut di repo backend yang privat dan isi
  `DB_SSL_CA` dengan path file di lingkungan Vercel.

Set `SANCTUM_STATEFUL_DOMAINS` ke domain frontend tanpa skema
(mis. `lms-kesetaraan-web.vercel.app`) dan tambahkan URL origin frontend
(`https://lms-kesetaraan-web.vercel.app`) ke `allowed_origins` pada
`backend/config/cors.php`. Jalankan migrasi database production satu kali
sebelum login digunakan. Pastikan database memiliki akun yang akan dipakai.

Jika runtime Vercel sudah pernah memakai konfigurasi cache, redeploy setelah
mengubah environment variables agar konfigurasi terbaru diterapkan.

## 2. Web (Next.js) — Vercel

```bash
cd web
vercel link
vercel env add NEXT_PUBLIC_API_URL   # isi: https://lms-kesetaraan-api.vercel.app/api/api
vercel --prod
```

Set Root Directory project frontend ke `web` (atau root repo web jika repo
frontend terpisah). Untuk backend yang dideploy sebagai fungsi Vercel dengan
`backend/vercel.json`, `NEXT_PUBLIC_API_URL` harus berakhir dengan `/api/api`
tanpa garis miring di akhir. Prefix pertama adalah route fungsi Vercel dan
prefix kedua adalah route API Laravel. Pastikan domain frontend yang sebenarnya
diizinkan oleh CORS backend.

Preview URL Vercel untuk project `lms-kesetaraan` juga diizinkan oleh pola CORS
terbatas di `backend/config/cors.php`. Jika memakai nama project atau domain
preview yang berbeda, tambahkan origin/domain tersebut secara eksplisit. Setelah
mengubah CORS backend atau `NEXT_PUBLIC_API_URL`, deploy ulang backend dan
frontend; variabel `NEXT_PUBLIC_*` dimasukkan saat proses build.

## 3. Mobile (Flutter) — Android & iOS

### Android (Play Store)

```bash
flutter build appbundle --release --dart-define=API_BASE_URL=https://api.lms-kesetaraan.sch.id/api
# Upload build/app/outputs/bundle/release/app-release.aab ke Google Play Console
```

- Isi Data Safety form (aplikasi mengakses data pribadi murid/guru — nama, NIS/NIP, nilai).
- Target audiens: pastikan menandai bahwa aplikasi ditujukan untuk pendidikan, bukan anak di bawah 13
  tahun secara eksklusif (Paket A biasanya diikuti usia setara SD ke atas) — cek kebijakan Google Play
  Families jika ada murid di bawah umur.

### iOS (App Store)

```bash
flutter build ipa --release --dart-define=API_BASE_URL=https://api.lms-kesetaraan.sch.id/api
# Upload via Xcode Organizer atau `xcrun altool` ke App Store Connect
```

- Perlu Apple Developer Program (berbayar tahunan).
- Isi App Privacy (Data Collected: nama, email, academic records).

### Firebase Cloud Messaging (push notification, dipakai reminder pertemuan)

1. Buat project di [Firebase Console](https://console.firebase.google.com).
2. `flutterfire configure` di folder `mobile/` → generate `firebase_options.dart`.
3. Isi `FCM_SERVER_KEY` & `FCM_PROJECT_ID` di backend `.env`.
4. Implementasikan `App\Services\FcmService` (belum ada di scaffold — lihat TODO di
   `SendPertemuanReminderJob`) untuk mengirim push dari Laravel.

## 4. Storage (S3 / Cloudinary)

- Untuk file materi, lampiran tugas, banner pengumuman: gunakan S3-compatible storage
  (AWS S3, DigitalOcean Spaces, atau Cloudinary).
- Set `FILESYSTEM_DISK=s3` + `AWS_*` di `.env` backend.
- Untuk Cloudinary: install `cloudinary-labs/cloudinary-laravel` dan set driver custom.

## 5. Checklist sebelum go-live

- [ ] HTTPS aktif di API & Web (Let's Encrypt / Vercel otomatis).
- [ ] `.env` production: `APP_DEBUG=false`, `APP_ENV=production`.
- [ ] Backup database terjadwal (mis. `mysqldump` harian via cron + upload ke S3).
- [ ] Rate limiting login (`throttle:login` di route, cegah brute-force NIS/NIP).
- [ ] Uji beban ringan (mis. `k6` atau `ab`) untuk endpoint kuis (potensi banyak murid akses bersamaan).
- [ ] Uji reminder pertemuan online end-to-end (queue worker + scheduler jalan).
- [ ] Uji ekspor Excel/PDF dengan data besar (>500 baris) untuk cek performa.
- [ ] Siapkan monitoring (Laravel Telescope untuk dev, Sentry/Bugsnag untuk production).
