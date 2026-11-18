import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'storage/secure_storage.dart';

/// Pilihan bahasa aplikasi. CATATAN JUJUR: baru mencakup label navigasi utama
/// (lihat [AppStrings]) — menerjemahkan seluruh isi aplikasi (semua layar
/// fitur) adalah pekerjaan terpisah yang jauh lebih besar dan belum dikerjakan.
/// Ini kerangka + satu contoh yang benar-benar berfungsi, bukan terjemahan penuh.
enum AppLanguage { id, en, zh, ms }

extension AppLanguageLabel on AppLanguage {
  String get label => switch (this) {
        AppLanguage.id => 'Bahasa Indonesia',
        AppLanguage.en => 'English',
        AppLanguage.zh => '中文 (Mandarin)',
        AppLanguage.ms => 'Bahasa Melayu',
      };

  Locale get locale => switch (this) {
        AppLanguage.id => const Locale('id'),
        AppLanguage.en => const Locale('en'),
        AppLanguage.zh => const Locale('zh'),
        AppLanguage.ms => const Locale('ms'),
      };
}

class LocaleController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.id;
  AppLanguage get language => _language;

  Future<void> load() async {
    final saved = await SecureStorage.instance.read('language');
    _language = AppLanguage.values.firstWhere((l) => l.name == saved, orElse: () => AppLanguage.id);
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    notifyListeners();
    await SecureStorage.instance.write('language', lang.name);
  }
}

/// Kamus string kecil untuk elemen navigasi utama — dipakai [AppBottomNav] &
/// [MuridAppBar] supaya pilihan bahasa terasa nyata, bukan cuma dialog kosong.
class AppStrings {
  const AppStrings._(this._lang);
  final AppLanguage _lang;

  static AppStrings of(BuildContext context) {
    final lang = context.watch<LocaleController>().language;
    return AppStrings._(lang);
  }

  String _t(String id, String en, String zh, String ms) => switch (_lang) {
        AppLanguage.id => id,
        AppLanguage.en => en,
        AppLanguage.zh => zh,
        AppLanguage.ms => ms,
      };

  String get home => _t('Home', 'Home', '首页', 'Utama');
  String get notifikasi => _t('Notifikasi', 'Notifications', '通知', 'Notifikasi');
  String get chats => _t('Chats', 'Chats', '聊天', 'Sembang');
  String get profil => _t('Profil', 'Profile', '个人资料', 'Profil');
  String get halo => _t('Halo,', 'Hello,', '你好，', 'Helo,');
  String get keluar => _t('Keluar', 'Log out', '退出登录', 'Log keluar');
}
