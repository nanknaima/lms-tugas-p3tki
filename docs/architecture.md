# Arsitektur Sistem — LMS Kesetaraan (Paket A/B/C)

## 1. Gambaran Umum

Sistem terdiri dari **satu backend API (shared)** yang dikonsumsi oleh **dua klien terpisah**: aplikasi Web (Next.js) dan aplikasi Mobile (Flutter, Android/iOS). Backend dibangun dengan **Laravel** (REST API + Sanctum token auth), menyimpan data di **PostgreSQL/MySQL**, file di **object storage (S3/Cloudinary-compatible)**, dan menggunakan **queue + scheduler** untuk notifikasi, reminder pertemuan online, dan proses export.

> Catatan penamaan: "shared API" berarti satu source of truth logika bisnis & otorisasi — web dan mobile tidak boleh punya logika bisnis duplikat (misal perhitungan nilai akhir), keduanya hanya memanggil endpoint yang sama.

## 2. Diagram Arsitektur

```mermaid
flowchart TB
    subgraph Clients["Klien"]
        WEB["Web App<br/>Next.js + TailwindCSS<br/>(Admin/Guru/Murid)"]
        MOB["Mobile App<br/>Flutter (Android/iOS)<br/>(Guru/Murid)"]
    end

    subgraph Edge["Edge / Delivery"]
        CDN["CDN / Vercel Edge<br/>(hosting Web)"]
        APPSTORE["Play Store / App Store<br/>(distribusi Mobile)"]
    end

    subgraph API["Backend API (Shared) — Laravel"]
        AUTH["Auth Service<br/>JWT/Sanctum + Refresh Token<br/>RBAC (Admin/Guru/Murid)"]
        REST["REST API Controllers<br/>Users, Kelas, Mapel, Materi,<br/>Tugas, Kuis, Absensi,<br/>Pengumuman, Pertemuan Online,<br/>Nilai Akhir & Kelulusan"]
        JOBS["Queue Workers<br/>(Laravel Queue)<br/>- Reminder pertemuan (H-1, H-15m)<br/>- Kirim email kredensial<br/>- Push notif (FCM)"]
        SCHED["Scheduler<br/>(Laravel Task Scheduling / cron)<br/>- Cek pertemuan mendatang<br/>- Auto-nonaktifkan pengumuman expired"]
        EXPORT["Export Service<br/>SheetJS/Laravel Excel (.xlsx)<br/>DomPDF/Puppeteer (.pdf)"]
    end

    subgraph Data["Data Layer"]
        DB[("PostgreSQL / MySQL<br/>users, kelas, mapel, materi,<br/>tugas, kuis, absensi,<br/>pengumuman, pertemuan_online,<br/>nilai_akhir, notifikasi")]
        CACHE[("Redis<br/>cache, queue driver,<br/>session, rate limit")]
        STORAGE[("Object Storage<br/>S3 / Cloudinary<br/>materi, lampiran tugas,<br/>banner pengumuman, avatar")]
    end

    subgraph Ext["Layanan Eksternal"]
        MAIL["Email Provider<br/>(SMTP/SES/Postmark)"]
        FCM["Firebase Cloud Messaging<br/>(push notification)"]
        MEET["Zoom / Google Meet<br/>(link eksternal, tidak di-embed<br/>kecuali via SDK opsional)"]
        SOCKET["Realtime Server<br/>Socket.io / Laravel Reverb<br/>(notif live, chat/forum)"]
    end

    WEB --> CDN --> REST
    MOB --> APPSTORE
    MOB --> REST
    WEB -. websocket .-> SOCKET
    MOB -. websocket .-> SOCKET

    REST --> AUTH
    REST --> DB
    REST --> STORAGE
    REST --> EXPORT
    REST --> JOBS
    SCHED --> JOBS
    JOBS --> MAIL
    JOBS --> FCM
    JOBS --> DB
    REST -.link only.-> MEET
    SOCKET --> CACHE
    REST --> CACHE
```

## 3. Prinsip Desain

1. **Satu backend, dua frontend.** Semua aturan bisnis (bobot nilai, RBAC 1 guru = 1 mapel, generate NIS, validasi kelulusan) hidup di backend, bukan di client.
2. **Stateless API + token auth.** Sanctum personal access token (mobile) / SPA cookie-token (web) + refresh token, supaya web dan mobile pakai mekanisme auth yang konsisten.
3. **Role-Based Access Control (RBAC)** diterapkan sebagai middleware (`role:admin`, `role:guru`, `role:murid`) + policy per-resource (mis. guru hanya boleh CRUD tugas pada `mapel_id` yang diampunya).
4. **Async untuk hal yang tidak butuh respons instan**: reminder pertemuan, email kredensial, push notification, dan generate file besar (export Excel/PDF) dikerjakan lewat queue agar API tetap responsif.
5. **Storage terpisah dari DB**: semua file (materi, lampiran tugas, banner pengumuman) disimpan di object storage, DB hanya menyimpan URL/path.
6. **Audit trail**: setiap create/update/delete pada entitas penting (nilai, kelulusan, akun) dicatat ke tabel/log terpisah (lihat aturan bisnis #15 pada spesifikasi).
7. **Soft delete** untuk `users` (guru/murid) agar riwayat nilai & absensi tetap konsisten secara referensial walau akun dinonaktifkan.

## 4. Alur Autentikasi Ringkas

```mermaid
sequenceDiagram
    participant U as User (Web/Mobile)
    participant API as Laravel API
    participant DB as Database

    U->>API: POST /api/auth/login {identifier, password}
    Note right of U: identifier = email (admin/guru/murid),<br/>NIP (guru), atau NIS (murid)
    API->>DB: Cari user by email/nip/nis
    DB-->>API: User + role
    API->>API: Verify password, generate access_token + refresh_token
    API-->>U: {access_token, refresh_token, role, user}
    U->>API: Request selanjutnya dengan Authorization: Bearer <access_token>
    API->>API: Middleware auth:sanctum + role:xxx
    API-->>U: Response sesuai hak akses role
```

## 5. Alur Pertemuan Online (ringkas)

```mermaid
sequenceDiagram
    participant G as Guru
    participant API as API
    participant Q as Queue/Scheduler
    participant M as Murid

    G->>API: POST /api/pertemuan-online {mapel_id, link, tanggal, jam, agenda}
    API->>API: Validasi format link Zoom/Meet
    API-->>G: 201 Created
    Q->>API: Scheduler cek tiap menit: pertemuan H-1 & H-15m
    Q->>M: Kirim reminder (email + push FCM)
    M->>API: GET /api/pertemuan-online/upcoming
    API-->>M: Tombol "Join Meeting" aktif (10 menit sebelum jadwal)
    M->>API: (klik Join) redirect ke link Zoom/Meet
```

## 6. Non-Functional Notes

- **Skalabilitas**: backend stateless di belakang load balancer; queue worker & scheduler bisa di-scale terpisah dari web server.
- **Keamanan**: rate limiting login, password hashing (bcrypt/argon2), signed URL untuk file privat (materi/lampiran), validasi role di setiap endpoint (bukan hanya di UI).
- **Observability**: log terstruktur (audit trail) + error tracking (mis. Sentry) direkomendasikan sebelum go-live.
