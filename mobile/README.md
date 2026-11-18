# Mobile — LMS Kesetaraan (Flutter)

## Status scaffold ini

Sandbox tempat proyek ini dibuat tidak memiliki Flutter SDK terpasang (dan tidak ada akses ke
pub.dev untuk mengunduh package), sehingga folder `android/` dan `ios/` platform-native serta
`flutter pub get` **tidak bisa dijalankan/diverifikasi di sini**. Kode Dart di `lib/` ditulis
tangan mengikuti struktur project Flutter standar dan konsisten dengan API yang sama persis
dipakai oleh web (`docs/api-endpoints.md`) — auth, RBAC, dan seluruh alur bisnis identik.

## Setup lokal

```bash
flutter create --org id.sch.lmskesetaraan --project-name lms_kesetaraan .
# Perintah di atas akan mengisi folder android/ & ios/ yang masih kosong di scaffold ini
# TANPA menimpa folder lib/ dan pubspec.yaml yang sudah ada (flutter create aman dijalankan
# di project existing untuk generate platform folder).

flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api   # emulator Android
flutter run --dart-define=API_BASE_URL=https://lms-kesetaraan-api.vercel.app/api  # iOS simulator
```

## Yang sudah diimplementasikan

- **Auth**: `AuthController` (login email/NIS/NIP, simpan token di `flutter_secure_storage`,
  auto-refresh via `ApiClient` interceptor — pola sama dengan `lib/api.ts` di web).
- **Routing berbasis role**: `app.dart` pakai `go_router` dengan `redirect` yang meniru
  `useAuth()` di web — belum login → `/login`, sudah login → dashboard sesuai role.
- **Pengumuman slide show**: `PengumumanSlideshowWidget` (carousel_slider, auto-play 5 detik,
  dot indicator, swipeable, badge "BARU"/"PIN") — versi mobile dari `PengumumanSlideshow.tsx`.
- **Pertemuan online**: `JoinMeetingButton` (ambil link asli dari backend saat ditekan agar
  validasi murid-terdaftar-di-kelas & window 10 menit tetap ditegakkan server-side).
- **Dashboard Guru & Murid**: lengkap dengan slideshow, daftar pertemuan terdekat, dan
  (khusus murid) tugas mendatang + bottom navigation (Home/Mapel/Tugas/Profil).

## Yang masih placeholder

Halaman Materi, Tugas (list & detail), Absensi guru, Kuis, dan Pertemuan Online detail
memakai `PlaceholderScreen` — endpoint API-nya sudah lengkap di backend, tinggal diisi
mengikuti pola `MuridDashboardScreen`/`GuruDashboardScreen` (panggil `ApiClient.instance.dio.get(...)`,
render list, navigasi via `go_router`).

## Firebase (push notification)

`firebase_core` & `firebase_messaging` sudah ada di `pubspec.yaml` tapi belum diinisialisasi
(lihat komentar di `main.dart`). Jalankan `flutterfire configure` setelah membuat project
Firebase untuk generate `firebase_options.dart`, lalu un-comment baris `Firebase.initializeApp`.
