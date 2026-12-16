import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/kartu_siswa_card.dart';
import '../../widgets/murid_app_bar.dart';
import '../auth/auth_controller.dart';

/// Layar "Kartu Siswa" — dibuka dari tile grid Kelasku, akses cepat ke kartu
/// identitas murid tanpa harus lewat halaman Profil.
class KartuSiswaScreen extends StatelessWidget {
  const KartuSiswaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;

    return Scaffold(
      appBar: const MuridAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeading('Kartu Siswa'),
          if (user != null) KartuSiswaCard(user: user) else const Center(child: CircularProgressIndicator()),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}
