import 'package:flutter/material.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Layar "Tagihan" — dibuka dari tile grid Kelasku. Belum ada modul
/// pembayaran/SPP di backend, jadi selalu tampil sebagai empty state (bukan
/// angka rekaan) sampai fitur billing benar-benar ada.
class TagihanScreen extends StatelessWidget {
  const TagihanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MuridAppBar(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeading('Tagihan'),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: const Column(
              children: [
                Icon(Icons.receipt_long_outlined, size: 40, color: Colors.grey),
                SizedBox(height: 12),
                Text('Tidak ada tagihan aktif saat ini.', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}
