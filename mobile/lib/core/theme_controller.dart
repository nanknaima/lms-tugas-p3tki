import 'package:flutter/material.dart';
import 'storage/secure_storage.dart';

/// State tema (terang/gelap) — dipersist ke secure storage supaya pilihan
/// user tetap tersimpan setelah app ditutup.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  Future<void> load() async {
    final saved = await SecureStorage.instance.read('theme_mode');
    if (saved == 'dark') {
      _mode = ThemeMode.dark;
    } else if (saved == 'light') {
      _mode = ThemeMode.light;
    } else {
      _mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    await SecureStorage.instance.write(
      'theme_mode',
      mode == ThemeMode.dark ? 'dark' : (mode == ThemeMode.light ? 'light' : 'system'),
    );
  }
}
