import 'package:flutter/material.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Layar "Pendaftaran Acara Wisuda" — dibuka dari tile grid Kelasku. Belum
/// ada modul acara/wisuda di backend, jadi ditampilkan sebagai info sementara.
class WisudaScreen extends StatelessWidget {
  const WisudaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MuridAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeading('Pendaftaran Acara Wisuda'),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: const Column(
              children: [
                Icon(Icons.school_outlined, size: 40, color: Colors.grey),
                SizedBox(height: 12),
                Text(
                  'Belum ada jadwal wisuda yang dibuka pendaftarannya.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}
