import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../core/locale_controller.dart';
import '../../core/theme_controller.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';
import '../auth/auth_controller.dart';

/// "Pengaturan" — item menu dropdown akun: Akun (ganti password, hapus akun),
/// Bahasa, dan Dark Mode.
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({
    super.key,
    this.appBar = const MuridAppBar(),
    this.bottomNavigationBar = const AppBottomNav(currentIndex: 3),
  });

  /// Guru memakai [GuruAppBar] + tanpa bottom nav lewat parameter ini,
  /// supaya screen ini tidak perlu diduplikasi untuk dua role.
  final PreferredSizeWidget appBar;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeading('Pengaturan'),
          _SectionTitle('Akun'),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.lock_outline, color: Color(0xFF731B24)),
                title: const Text('Ganti Password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showGantiPassword(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Hapus Akun', style: TextStyle(color: Colors.red)),
                trailing: const Icon(Icons.chevron_right, color: Colors.red),
                onTap: () => _showHapusAkun(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionTitle('Bahasa'),
          Consumer<LocaleController>(
            builder: (context, locale, _) {
              return _SettingsCard(
                children: AppLanguage.values.map((lang) {
                  return RadioListTile<AppLanguage>(
                    value: lang,
                    groupValue: locale.language,
                    activeColor: const Color(0xFF731B24),
                    title: Text(lang.label),
                    onChanged: (v) {
                      if (v != null) locale.setLanguage(v);
                    },
                  );
                }).toList(),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              'Catatan: baru label navigasi utama yang berubah bahasa. Menerjemahkan seluruh isi aplikasi masih pekerjaan lanjutan.',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle('Tampilan'),
          Consumer<ThemeController>(
            builder: (context, theme, _) {
              return _SettingsCard(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    groupValue: ThemeMode.light,
                    activeColor: const Color(0xFF731B24),
                    title: const Text('Terang'),
                    onChanged: (v) => theme.setMode(v!),
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    groupValue: ThemeMode.light,
                    activeColor: const Color(0xFF731B24),
                    title: const Text('Gelap'),
                    subtitle: const Text('Belum tersedia'),
                    onChanged: null,
                  ),
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    groupValue: ThemeMode.light,
                    activeColor: const Color(0xFF731B24),
                    title: const Text('Ikuti Sistem'),
                    subtitle: const Text('Belum tersedia'),
                    onChanged: null,
                  ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey)),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

void _showGantiPassword(BuildContext context) {
  final lamaController = TextEditingController();
  final baruController = TextEditingController();
  final konfirmasiController = TextEditingController();
  var saving = false;
  String? error;

  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> simpan() async {
            if (baruController.text.length < 8) {
              setDialogState(() => error = 'Password baru minimal 8 karakter.');
              return;
            }
            if (baruController.text != konfirmasiController.text) {
              setDialogState(() => error = 'Konfirmasi password tidak cocok.');
              return;
            }
            setDialogState(() {
              saving = true;
              error = null;
            });
            try {
              await ApiClient.instance.dio.put('/profile', data: {
                'password_saat_ini': lamaController.text,
                'password_baru': baruController.text,
                'password_baru_confirmation': konfirmasiController.text,
              });
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password berhasil diganti.')),
                );
              }
            } catch (_) {
              setDialogState(() {
                saving = false;
                error = 'Gagal mengganti password. Periksa password saat ini.';
              });
            }
          }

          return AlertDialog(
            title: const Text('Ganti Password'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: lamaController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password saat ini'),
                  ),
                  TextField(
                    controller: baruController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password baru'),
                  ),
                  TextField(
                    controller: konfirmasiController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Ulangi password baru'),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: saving ? null : simpan,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                child: saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );
}

void _showHapusAkun(BuildContext context) {
  final passwordController = TextEditingController();
  var saving = false;
  String? error;

  showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          Future<void> hapus() async {
            if (passwordController.text.isEmpty) {
              setDialogState(() => error = 'Masukkan password untuk konfirmasi.');
              return;
            }
            setDialogState(() {
              saving = true;
              error = null;
            });
            try {
              await ApiClient.instance.dio.delete('/profile', data: {'password': passwordController.text});
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                await context.read<AuthController>().logout();
                if (context.mounted) context.go('/login');
              }
            } catch (_) {
              setDialogState(() {
                saving = false;
                error = 'Gagal menghapus akun. Periksa password Anda.';
              });
            }
          }

          return AlertDialog(
            title: const Text('Hapus Akun'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Akun yang dihapus tidak bisa dipakai login lagi. Masukkan password untuk konfirmasi.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: saving ? null : hapus,
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Hapus Akun'),
              ),
            ],
          );
        },
      );
    },
  );
}
