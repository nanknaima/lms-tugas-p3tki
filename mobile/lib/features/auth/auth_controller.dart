import 'package:flutter/foundation.dart';
import '../../core/api_client.dart';
import '../../core/storage/secure_storage.dart';
import '../../models/user.dart';

/// State autentikasi global — dipakai lewat Provider di app.dart.
/// identifier login: email (semua role), NIP (guru), atau NIS (murid).
class AuthController extends ChangeNotifier {
  AppUser? _user;
  bool _loading = true;

  AppUser? get user => _user;
  bool get loading => _loading;
  bool get isLoggedIn => _user != null;

  Future<void> bootstrap() async {
    final token = await SecureStorage.instance.accessToken;
    if (token == null) {
      _loading = false;
      notifyListeners();
      return;
    }
    await fetchMe();
  }

  Future<void> fetchMe() async {
    try {
      final res = await ApiClient.instance.dio.get('/auth/me');
      final user = AppUser.fromJson(res.data['data']);
      // Admin belum didukung di mobile (lihat catatan di AppUser) — sesi lama
      // milik admin (mis. dari sebelum pembatasan ini ada) dibersihkan diam-diam,
      // sehingga pengguna kembali ke layar login alih-alih nyasar ke dashboard Murid.
      if (user.role == 'admin') {
        await SecureStorage.instance.clear();
        _user = null;
      } else {
        _user = user;
      }
    } catch (_) {
      _user = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String identifier, String password) async {
    try {
      final res = await ApiClient.instance.dio.post('/auth/login', data: {
        'identifier': identifier,
        'password': password,
      });
      final data = res.data['data'];
      final user = AppUser.fromJson(data['user']);

      // Admin sengaja hanya tersedia di versi web (kelola data/laporan lebih
      // cocok di layar besar) — token TIDAK disimpan supaya tidak ada sesi
      // admin yang nyasar ke dashboard Murid/Guru di mobile.
      if (user.role == 'admin') {
        return 'Akun Admin hanya bisa digunakan di aplikasi web sekolah. Silakan buka lewat browser di komputer.';
      }

      await SecureStorage.instance.saveTokens(
        access: data['access_token'],
        refresh: data['refresh_token'],
      );
      // Response login cuma bawa field User dasar (tanpa muridProfile.kelas) —
      // fetchMe() melengkapi data (kelas/paket) yang dipakai Kartu Siswa di Profil.
      await fetchMe();
      return null; // null = sukses
    } catch (e) {
      return 'Login gagal. Periksa kembali email/NIS/NIP dan password.';
    }
  }

  /// Perbarui data user saat ini tanpa fetch ulang ke /auth/me — dipakai
  /// setelah upload foto profil (POST /profile/avatar) yang sudah mengembalikan
  /// objek User terbaru di response-nya.
  void setUser(AppUser user) {
    _user = user;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await ApiClient.instance.dio.post('/auth/logout');
    } catch (_) {}
    await SecureStorage.instance.clear();
    _user = null;
    notifyListeners();
  }
}
