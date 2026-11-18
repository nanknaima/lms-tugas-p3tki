/// Info promosi sekolah untuk slideshow di halaman login (mobile) — versi
/// Dart dari web/src/lib/school.ts (SEKOLAH.keunggulan). Ganti teks/ikon
/// sesuai kebutuhan, atau ganti nanti dengan gambar asli.
class KeunggulanSekolah {
  const KeunggulanSekolah({required this.icon, required this.title, required this.text});

  final String icon;
  final String title;
  final String text;
}

class SchoolInfo {
  static const nama = 'PKBM PPI Taiwan';
  static const tagline = 'Sekolah Kesetaraan Paket A, B & C untuk WNI di Taiwan';

  static const keunggulan = [
    KeunggulanSekolah(
      icon: '🎓',
      title: 'Ijazah setara & diakui',
      text:
          'Lulusan Paket A/B/C setara SD/SMP/SMA dan diakui untuk melanjutkan sekolah atau melamar kerja di Indonesia maupun luar negeri.',
    ),
    KeunggulanSekolah(
      icon: '🕒',
      title: 'Belajar fleksibel',
      text: 'Kelas online & materi bisa diakses kapan saja, cocok untuk yang bekerja penuh waktu di Taiwan.',
    ),
    KeunggulanSekolah(
      icon: '🇮🇩',
      title: 'Diajar guru berbahasa Indonesia',
      text: 'Semua pengajar dan materi menggunakan Bahasa Indonesia, disesuaikan kurikulum kesetaraan nasional.',
    ),
    KeunggulanSekolah(
      icon: '🤝',
      title: 'Pendampingan langsung',
      text: 'Tim admin & wali kelas siap membantu lewat WhatsApp untuk kendala akademik maupun teknis.',
    ),
  ];
}
