import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/pengumuman_slideshow.dart';

/// Tab "Pengumuman" di halaman detail mapel — menampilkan pengumuman sekolah
/// (backend belum mendukung pengumuman khusus per-mapel, sama seperti versi web).
class PengumumanTab extends StatelessWidget {
  const PengumumanTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PengumumanSlideshowWidget(onTapItem: (item) => context.push('/pengumuman/${item.id}')),
          const SizedBox(height: 12),
          Text(
            'Menampilkan seluruh pengumuman sekolah, bukan khusus mata pelajaran ini.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
