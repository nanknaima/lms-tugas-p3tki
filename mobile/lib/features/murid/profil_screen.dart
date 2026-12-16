import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';
import '../auth/auth_controller.dart';

/// Halaman Profil (tab bottom nav) — ringkasan identitas + daftar menu akun
/// yang sama dengan dropdown di avatar appbar (lihat [MuridAppBar]). Edit
/// profil, kartu studi, media library, pengaturan, & bantuan masing-masing
/// punya layar sendiri, diakses dari sini atau dari dropdown avatar.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;

    return Scaffold(
      appBar: const MuridAppBar(),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const PageHeading('Profil'),
                InkWell(
                  onTap: () => context.push('/murid/kelola-profil'),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: const Color(0xFF731B24),
                          backgroundImage: user.avatarUrl != null ? CachedNetworkImageProvider(user.avatarUrl!) : null,
                          child: user.avatarUrl == null
                              ? Text(
                                  user.nama.isNotEmpty ? user.nama[0].toUpperCase() : '?',
                                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                                )
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.nama,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(user.email, style: const TextStyle(color: Colors.grey, fontSize: 12), overflow: TextOverflow.ellipsis),
                              if (user.nis != null)
                                Text('NIS: ${user.nis}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                if (user.bio != null && user.bio!.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
                    child: Text(user.bio!, style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  ),
                ],
                const SizedBox(height: 20),
                _MenuList(),
              ],
            ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}

class _MenuList extends StatelessWidget {
  static const _items = [
    (icon: Icons.person_outline, label: 'Kelola Profil', path: '/murid/kelola-profil'),
    (icon: Icons.badge_outlined, label: 'Kartu Studi', path: '/murid/kartu-siswa'),
    (icon: Icons.perm_media_outlined, label: 'Media Library', path: '/murid/media-library'),
    (icon: Icons.settings_outlined, label: 'Pengaturan', path: '/murid/pengaturan'),
    (icon: Icons.help_outline, label: 'Bantuan dan Dukungan', path: '/murid/bantuan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3)),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final item in _items) ...[
                ListTile(
                  leading: Icon(item.icon, color: const Color(0xFF731B24)),
                  title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => context.push(item.path),
                ),
                if (item != _items.last) const Divider(height: 1),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.read<AuthController>().logout(),
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            label: const Text('Keluar', style: TextStyle(color: Colors.redAccent)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.redAccent),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }
}
