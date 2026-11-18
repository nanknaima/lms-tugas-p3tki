import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../features/auth/auth_controller.dart';

/// AppBar teal bersama — dipakai di semua layar murid (Dashboard, Mapel, Chats,
/// Absensi, Nilai Akhir, Profil, Tagihan, Kartu Siswa, Progres Belajar,
/// Wisuda) supaya identitas (avatar -> Profil) selalu ada di semua halaman.
/// Sengaja tanpa tombol back — navigasi tetap bisa lewat gesture/tombol back
/// bawaan OS. Tombol Keluar sengaja TIDAK di sini lagi — hanya ada di halaman
/// Profil (lihat ProfilScreen) supaya tidak bisa ter-tap tidak sengaja dari
/// halaman manapun.
class MuridAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MuridAppBar({super.key, this.bottom});

  /// Slot tambahan di bawah baris identitas — dipakai MapelDetailScreen untuk
  /// menaruh strip statistik kelas + TabBar-nya tanpa kehilangan AppBar bersama ini.
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(64 + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;

    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      backgroundColor: const Color(0xFF0D9488),
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      bottom: bottom,
      titleSpacing: 12,
      title: PopupMenuButton<_AkunMenu>(
        offset: const Offset(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onSelected: (item) => _handleAkunMenu(context, item),
        itemBuilder: (context) => const [
          PopupMenuItem(value: _AkunMenu.kelolaProfil, child: _MenuRow(Icons.person_outline, 'Kelola Profil')),
          PopupMenuItem(value: _AkunMenu.kartuStudi, child: _MenuRow(Icons.badge_outlined, 'Kartu Studi')),
          PopupMenuItem(value: _AkunMenu.mediaLibrary, child: _MenuRow(Icons.perm_media_outlined, 'Media Library')),
          PopupMenuItem(value: _AkunMenu.pengaturan, child: _MenuRow(Icons.settings_outlined, 'Pengaturan')),
          PopupMenuItem(value: _AkunMenu.bantuan, child: _MenuRow(Icons.help_outline, 'Bantuan dan Dukungan')),
          PopupMenuDivider(),
          PopupMenuItem(
            value: _AkunMenu.keluar,
            child: _MenuRow(Icons.logout, 'Keluar', color: Colors.redAccent),
          ),
        ],
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white24,
              child: Text(
                (user?.nama.isNotEmpty ?? false) ? user!.nama[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${user?.nama ?? "Murid"}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text('Murid · LMS Kesetaraan', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.white70),
          ],
        ),
      ),
    );
  }
}

enum _AkunMenu { kelolaProfil, kartuStudi, mediaLibrary, pengaturan, bantuan, keluar }

void _handleAkunMenu(BuildContext context, _AkunMenu item) {
  switch (item) {
    case _AkunMenu.kelolaProfil:
      context.push('/murid/kelola-profil');
    case _AkunMenu.kartuStudi:
      context.push('/murid/kartu-siswa');
    case _AkunMenu.mediaLibrary:
      context.push('/murid/media-library');
    case _AkunMenu.pengaturan:
      context.push('/murid/pengaturan');
    case _AkunMenu.bantuan:
      context.push('/murid/bantuan');
    case _AkunMenu.keluar:
      context.read<AuthController>().logout();
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, {this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color ?? const Color(0xFF0D9488)),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color, fontSize: 14)),
      ],
    );
  }
}

/// Judul halaman ringkas — pengganti judul AppBar bawaan (dihapus supaya
/// [MuridAppBar] bisa dipakai seragam di semua layar tanpa tombol back).
class PageHeading extends StatelessWidget {
  const PageHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
