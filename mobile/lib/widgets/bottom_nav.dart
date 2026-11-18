import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bottom navigation murid: Home, Notifikasi, Chats, Profil — dipasang di
/// SEMUA layar murid (lihat [currentIndex] per layar) supaya selalu terlihat
/// di manapun user berada, bukan cuma di Dashboard.
///
/// Navigasi antar tab pakai `context.go` (bukan `push`) supaya berpindah tab
/// tidak menumpuk history — konsisten dengan pola tab bar pada umumnya.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  static const _routes = ['/murid/dashboard', '/notifikasi', '/murid/chats', '/murid/profil'];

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
