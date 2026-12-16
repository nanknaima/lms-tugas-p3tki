import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bottom navigation murid: Home, Notifikasi, Chats, Profil — dipasang di
/// SEMUA layar murid (lihat [currentIndex] per layar) supaya selalu terlihat
/// di manapun user berada, bukan cuma di Dashboard.
///
/// Navigasi antar tab pakai `context.go` (bukan `push`) supaya berpindah tab
/// tidak menumpuk history — konsisten dengan pola tab bar pada umumnya.
///
/// [currentIndex] = [AppBottomNav.tanpaTab] (-1) dipakai layar yang BUKAN
/// salah satu dari 4 tab (Mapel, Absensi, Nilai Akhir, dst). Dengan begitu
/// tidak ada tab yang menyala, sehingga pengguna tidak salah mengira sedang
/// berada di tab "Profil" atau "Chats".
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  /// Nilai [currentIndex] untuk layar di luar 4 tab utama.
  static const int tanpaTab = -1;

  final int currentIndex;

  static const _routes = ['/murid/dashboard', '/notifikasi', '/murid/chats', '/murid/profil'];

  @override
  Widget build(BuildContext context) {
    return PustaraBottomNav(currentIndex: currentIndex, routes: _routes);
  }
}

/// Tampilan bottom nav bersama untuk murid & guru (lihat [AppBottomNav] dan
/// GuruBottomNav) supaya gaya, ukuran label, dan perilaku tab selalu sama.
class PustaraBottomNav extends StatelessWidget {
  const PustaraBottomNav({super.key, required this.currentIndex, required this.routes});

  final int currentIndex;
  final List<String> routes;

  static const _maroon = Color(0xFF731B24);

  @override
  Widget build(BuildContext context) {
    final adaTabAktif = currentIndex >= 0 && currentIndex < routes.length;

    return BottomNavigationBar(
      // BottomNavigationBar wajib punya index valid; saat tidak ada tab aktif
      // kita pakai 0 tetapi warnanya disamakan dengan tab non-aktif.
      currentIndex: adaTabAktif ? currentIndex : 0,
      onTap: (i) {
        if (adaTabAktif && i == currentIndex) return;
        context.go(routes[i]);
      },
      selectedItemColor: adaTabAktif ? _maroon : Colors.grey.shade600,
      unselectedItemColor: Colors.grey.shade600,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      selectedLabelStyle: TextStyle(fontWeight: adaTabAktif ? FontWeight.w600 : FontWeight.normal),
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: Icon(adaTabAktif ? Icons.home : Icons.home_outlined),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.notifications_outlined),
          activeIcon: Icon(adaTabAktif ? Icons.notifications : Icons.notifications_outlined),
          label: 'Notifikasi',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.chat_bubble_outline),
          activeIcon: Icon(adaTabAktif ? Icons.chat_bubble : Icons.chat_bubble_outline),
          label: 'Chats',
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline),
          activeIcon: Icon(adaTabAktif ? Icons.person : Icons.person_outline),
          label: 'Profil',
        ),
      ],
    );
  }
}
