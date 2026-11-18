import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bottom navigation guru: Home, Notifikasi, Chats, Profil — sama persis
/// polanya dengan [AppBottomNav] milik murid, dipasang di SEMUA layar guru
/// (lihat [currentIndex] per layar) supaya selalu terlihat di manapun guru
/// berada, bukan cuma di Dashboard. Layar yang bukan salah satu dari 4 tab
/// ini (Materi, Tugas, Absensi, dst — dibuka dari grid menu Dashboard) tetap
/// pakai tab terdekat (index 3/Profil), konsisten dengan pola yang sama di
/// sisi murid untuk layar-layar sejenis.
class GuruBottomNav extends StatelessWidget {
  const GuruBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _routes = ['/guru/dashboard', '/notifikasi', '/guru/chats', '/guru/profil'];

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) {
        if (i == currentIndex) return;
        context.go(_routes[i]);
      },
      selectedItemColor: const Color(0xFF0D9488),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), label: 'Notifikasi'),
        BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
      ],
    );
  }
}
