import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan token terenkripsi (Keychain di iOS, EncryptedSharedPreferences di Android).
/// Dipakai oleh [ApiClient] untuk menyimpan access & refresh token.
class SecureStorage {
  SecureStorage._();
  static final SecureStorage instance = SecureStorage._();

  final _storage = const FlutterSecureStorage();

  static const _accessTokenKey = 'lms_access_token';
  static const _refreshTokenKey = 'lms_refresh_token';

  Future<void> saveTokens({required String access, required String refresh}) async {
    await _storage.write(key: _accessTokenKey, value: access);
    await _storage.write(key: _refreshTokenKey, value: refresh);
  }

  Future<String?> get accessToken => _storage.read(key: _accessTokenKey);
  Future<String?> get refreshToken => _storage.read(key: _refreshTokenKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  /// Penyimpanan preferensi generik (tema, bahasa, dsb.) — pakai secure
  /// storage yang sudah ada supaya tidak perlu nambah paket shared_preferences.
  Future<String?> read(String key) => _storage.read(key: 'pref_$key');
  Future<void> write(String key, String value) => _storage.write(key: 'pref_$key', value: value);
}
