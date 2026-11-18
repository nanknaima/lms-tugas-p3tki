import 'package:flutter/material.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

class _Faq {
  const _Faq(this.pertanyaan, this.jawaban);
  final String pertanyaan;
  final String jawaban;
}

const _faqs = [
  _Faq('Bagaimana cara mengumpulkan tugas?', 'Buka tab Chats -> pilih kelas -> tab Tugas, lalu unggah jawaban Anda sebelum deadline.'),
  _Faq('Kenapa nama saya gagal diubah?', 'Pastikan koneksi internet stabil, lalu coba lagi dari menu Kelola Profil. Jika masih gagal, hubungi admin sekolah.'),
  _Faq('Bagaimana cara reset password?', 'Gunakan menu Pengaturan -> Akun -> Ganti Password. Jika lupa password lama, hubungi admin sekolah lewat halaman login.'),
  _Faq('Kapan rapor bisa dicetak?', 'Rapor resmi tetap dokumen fisik dari sekolah. Kartu Studi di aplikasi ini bisa dicetak/di-PDF sendiri sebagai identitas murid.'),
];

/// "Bantuan dan Dukungan" — item menu dropdown akun. Konten FAQ statis;
/// belum ada kontak admin terpusat di data aplikasi mobile ini untuk ditautkan.
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({
    super.key,
    this.appBar = const MuridAppBar(),
    this.bottomNavigationBar = const AppBottomNav(currentIndex: 3),
  });

  /// Guru memakai [GuruAppBar] + tanpa bottom nav lewat parameter ini,
  /// supaya screen ini tidak perlu diduplikasi untuk dua role.
  final PreferredSizeWidget appBar;
  final Widget? bottomNavigationBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const PageHeading('Bantuan dan Dukungan'),
          const Text('Pertanyaan yang Sering Diajukan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          ..._faqs.map((f) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ExpansionTile(
                  title: Text(f.pertanyaan, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(f.jawaban, style: const TextStyle(fontSize: 13, color: Colors.black87))],
                ),
              )),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFCCFBF1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.support_agent_outlined, color: Color(0xFF0D9488)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Kendala lain di luar FAQ di atas? Hubungi admin atau wali kelas Anda langsung.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF0D9488)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
