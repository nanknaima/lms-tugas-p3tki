/// Konfigurasi dasar aplikasi. Ganti [apiBaseUrl] sesuai environment
/// (dev/staging/prod) — idealnya lewat --dart-define saat build, bukan hardcode.
class AppConstants {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api', // 10.0.2.2 = localhost host dari Android emulator
  );

  static const int meetingJoinWindowMinutes = 10; // tombol Join aktif 10 menit sebelum jadwal
}
