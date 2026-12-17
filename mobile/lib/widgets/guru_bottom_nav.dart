import 'package:flutter/material.dart';
import 'bottom_nav.dart';

/// Bottom navigation guru: Home, Notifikasi, Chats, Profil — sama persis
/// polanya dengan [AppBottomNav] milik murid (memakai [PustaraBottomNav]),
/// dipasang di SEMUA layar guru supaya selalu terlihat.
///
/// Layar yang bukan salah satu dari 4 tab (Materi, Tugas, Absensi, dst —
/// dibuka dari grid menu Dashboard) memakai [GuruBottomNav.tanpaTab] (-1)
/// sehingga tidak ada tab yang menyala. Sebelumnya layar-layar ini menyalakan
/// tab "Profil", yang membuat pengguna bingung sedang berada di mana.
class GuruBottomNav extends StatelessWidget {
  const GuruBottomNav({super.key, required this.currentIndex});

  /// Nilai [currentIndex] untuk layar di luar 4 tab utama.
  static const int tanpaTab = -1;

  final int currentIndex;

  static const _routes = ['/guru/dashboard', '/notifikasi', '/guru/chats', '/guru/profil'];

  @override
  Widget build(BuildContext context) {
    return PustaraBottomNav(currentIndex: currentIndex, routes: _routes);
  }
}
