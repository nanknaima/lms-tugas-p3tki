# Struktur Folder Project

Monorepo dengan 3 sub-project independen yang berbagi satu backend API.

```
lms-kesetaraan/
├── docs/                          # Semua dokumentasi (dokumen ini)
│   ├── architecture.md
│   ├── erd.md
│   ├── folder-structure.md
│   ├── api-endpoints.md
│   ├── deployment.md
│   └── user-manual.pdf
├── backend/                       # Laravel 11 REST API (shared)
├── web/                            # Next.js 15 (App Router) + TailwindCSS
└── mobile/                         # Flutter (Android/iOS)
```

## 1. Backend (Laravel)

```
backend/
├── app/
│   ├── Http/
│   │   ├── Controllers/Api/
│   │   │   ├── Auth/
│   │   │   │   ├── LoginController.php
│   │   │   │   ├── LogoutController.php
│   │   │   │   └── RefreshTokenController.php
│   │   │   ├── Admin/
│   │   │   │   ├── DashboardController.php
│   │   │   │   ├── GuruController.php
│   │   │   │   ├── MuridController.php
│   │   │   │   ├── PendaftaranController.php
│   │   │   │   ├── KelasController.php
│   │   │   │   ├── MapelController.php
│   │   │   │   ├── BobotNilaiController.php
│   │   │   │   ├── KelulusanController.php
│   │   │   │   └── LaporanController.php
│   │   │   ├── Guru/
│   │   │   │   ├── MateriController.php
│   │   │   │   ├── TugasController.php
│   │   │   │   ├── SubmissionController.php
│   │   │   │   ├── KuisController.php
│   │   │   │   ├── SoalKuisController.php
│   │   │   │   ├── AbsensiController.php
│   │   │   │   ├── PertemuanOnlineController.php
│   │   │   │   ├── NilaiAkhirController.php
│   │   │   │   └── ExportController.php
│   │   │   ├── Murid/
│   │   │   │   ├── MateriDownloadController.php
│   │   │   │   ├── TugasSubmitController.php
│   │   │   │   ├── KuisKerjakanController.php
│   │   │   │   ├── NilaiController.php
│   │   │   │   └── PertemuanJoinController.php
│   │   │   ├── PengumumanController.php   # shared admin CRUD + all-role read
│   │   │   └── NotifikasiController.php
│   │   ├── Middleware/
│   │   │   ├── EnsureRole.php             # role:admin|guru|murid
│   │   │   ├── EnsureGuruOwnsMapel.php    # guru hanya akses mapel yang diampu
│   │   │   └── EnsureMuridInKelas.php     # murid hanya akses resource kelasnya
│   │   ├── Requests/                      # Form Request validation per endpoint
│   │   └── Resources/                     # API Resource (transformer JSON)
│   ├── Models/
│   │   ├── User.php
│   │   ├── GuruProfile.php
│   │   ├── MuridProfile.php
│   │   ├── Mapel.php
│   │   ├── Kelas.php
│   │   ├── Materi.php
│   │   ├── Tugas.php
│   │   ├── SubmissionTugas.php
│   │   ├── Kuis.php
│   │   ├── SoalKuis.php
│   │   ├── JawabanKuis.php
│   │   ├── Absensi.php
│   │   ├── Pendaftaran.php
│   │   ├── PertemuanOnline.php
│   │   ├── Pengumuman.php
│   │   ├── NilaiAkhir.php
│   │   ├── BobotNilaiConfig.php
│   │   ├── Notifikasi.php
│   │   └── AuditLog.php
│   ├── Services/
│   │   ├── NisGeneratorService.php        # format [PAKET][TAHUN][URUT]
│   │   ├── NilaiAkhirCalculatorService.php
│   │   ├── ExportExcelService.php
│   │   ├── ExportPdfService.php
│   │   └── MeetingLinkValidatorService.php
│   ├── Jobs/
│   │   ├── SendPendaftaranKredensialJob.php
│   │   ├── SendPertemuanReminderJob.php
│   │   └── SendPushNotificationJob.php
│   ├── Console/Commands/
│   │   └── CheckUpcomingMeetings.php      # dijadwalkan tiap menit
│   ├── Policies/
│   │   ├── TugasPolicy.php
│   │   ├── MateriPolicy.php
│   │   └── NilaiAkhirPolicy.php
│   └── Observers/
│       └── AuditLogObserver.php
├── database/
│   ├── migrations/                        # 1 file per tabel di erd.md
│   ├── seeders/
│   │   ├── DatabaseSeeder.php
│   │   ├── RolePermissionSeeder.php
│   │   └── DemoDataSeeder.php
│   └── factories/
├── routes/
│   ├── api.php
│   └── console.php
├── config/
│   ├── sanctum.php
│   ├── filesystems.php                    # driver s3/cloudinary
│   └── cors.php
├── .env.example
└── composer.json
```

## 2. Web (Next.js App Router)

```
web/
├── src/
│   ├── app/
│   │   ├── (auth)/
│   │   │   ├── login/page.tsx
│   │   │   └── daftar/page.tsx            # Pendaftaran murid baru (public)
│   │   ├── (admin)/
│   │   │   ├── layout.tsx                 # sidebar Admin
│   │   │   ├── dashboard/page.tsx
│   │   │   ├── guru/page.tsx
│   │   │   ├── murid/page.tsx
│   │   │   ├── pendaftaran/page.tsx
│   │   │   ├── kelas/page.tsx
│   │   │   ├── pengumuman/page.tsx
│   │   │   ├── kelulusan/page.tsx
│   │   │   └── laporan/page.tsx
│   │   ├── (guru)/
│   │   │   ├── layout.tsx                 # sidebar Guru
│   │   │   ├── dashboard/page.tsx
│   │   │   ├── materi/page.tsx
│   │   │   ├── tugas/page.tsx
│   │   │   ├── tugas/[id]/page.tsx        # grading view
│   │   │   ├── kuis/page.tsx
│   │   │   ├── absensi/page.tsx
│   │   │   ├── pertemuan-online/page.tsx
│   │   │   └── nilai-akhir/page.tsx
│   │   ├── (murid)/
│   │   │   ├── layout.tsx                 # bottom-nav style di mobile web
│   │   │   ├── dashboard/page.tsx         # slideshow pengumuman di sini
│   │   │   ├── materi/page.tsx
│   │   │   ├── tugas/[id]/page.tsx
│   │   │   ├── kuis/[id]/page.tsx
│   │   │   ├── nilai/page.tsx
│   │   │   └── pertemuan-online/page.tsx
│   │   ├── pengumuman/[id]/page.tsx       # halaman detail, shared semua role
│   │   ├── layout.tsx
│   │   └── globals.css
│   ├── components/
│   │   ├── ui/                            # Button, Card, Badge, Modal, Table...
│   │   ├── PengumumanSlideshow.tsx
│   │   ├── PertemuanOnlineCard.tsx
│   │   ├── TugasForm.tsx
│   │   ├── KuisPlayer.tsx
│   │   └── ExportButtons.tsx
│   ├── lib/
│   │   ├── api.ts                         # fetch wrapper + token refresh
│   │   ├── auth.ts
│   │   └── types.ts
│   └── hooks/
│       ├── useAuth.ts
│       └── usePengumuman.ts
├── public/
├── tailwind.config.ts
└── package.json
```

## 3. Mobile (Flutter)

```
mobile/
├── lib/
│   ├── main.dart
│   ├── app.dart                           # route table + role-based redirect
│   ├── core/
│   │   ├── api_client.dart                # dio + interceptor token refresh
│   │   ├── constants.dart
│   │   └── storage/secure_storage.dart
│   ├── models/
│   │   ├── user.dart
│   │   ├── pengumuman.dart
│   │   ├── pertemuan_online.dart
│   │   ├── tugas.dart
│   │   └── nilai_akhir.dart
│   ├── features/
│   │   ├── auth/
│   │   │   ├── login_screen.dart
│   │   │   └── auth_controller.dart
│   │   ├── guru/
│   │   │   ├── dashboard_screen.dart
│   │   │   ├── tugas/
│   │   │   ├── absensi/
│   │   │   └── pertemuan_online/
│   │   ├── murid/
│   │   │   ├── dashboard_screen.dart      # slideshow pengumuman widget
│   │   │   ├── materi/
│   │   │   ├── tugas/
│   │   │   ├── kuis/
│   │   │   └── pertemuan_online/
│   │   └── shared/
│   │       ├── pengumuman_slideshow.dart
│   │       └── notifikasi_screen.dart
│   └── widgets/
│       ├── bottom_nav.dart                # Home, Mapel, Tugas, Profil
│       └── join_meeting_button.dart
├── android/
├── ios/
└── pubspec.yaml
```
