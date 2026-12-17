import 'package:flutter/material.dart';

/// Tampilan keadaan kosong / gagal yang ramah, dipakai bersama di banyak
/// layar. Selalu berisi: ikon besar, judul singkat, penjelasan dengan bahasa
/// sehari-hari, dan (bila ada) satu tombol jalan keluar — misalnya
/// "Coba lagi" atau "Ambil Mata Pelajaran". Menggantikan teks abu-abu polos
/// seperti "Gagal memuat tugas." yang tidak memberi tahu pengguna apa yang
/// terjadi atau apa yang harus dilakukan.
///
/// Dibungkus [ListView] supaya tetap bisa ditarik ke bawah (pull-to-refresh)
/// saat diletakkan di dalam [RefreshIndicator].
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.judul,
    required this.pesan,
    this.labelAksi,
    this.onAksi,
    this.jenis = StateJenis.kosong,
  });

  /// Keadaan gagal memuat karena koneksi/server, dengan tombol "Coba lagi".
  factory StateView.gagal({Key? key, required VoidCallback onCobaLagi, String? pesan}) => StateView(
        key: key,
        icon: Icons.wifi_off_rounded,
        judul: 'Data belum bisa dimuat',
        pesan: pesan ?? 'Periksa koneksi internet Anda, lalu coba lagi. Tarik layar ke bawah juga bisa memuat ulang.',
        labelAksi: 'Coba lagi',
        onAksi: onCobaLagi,
        jenis: StateJenis.gagal,
      );

  final IconData icon;
  final String judul;
  final String pesan;
  final String? labelAksi;
  final VoidCallback? onAksi;
  final StateJenis jenis;

  static const _maroon = Color(0xFF731B24);

  @override
  Widget build(BuildContext context) {
    final gagal = jenis == StateJenis.gagal;
    final warnaLatar = gagal ? const Color(0xFFFFF1E6) : const Color(0xFFF1DFE1);
    final warnaIkon = gagal ? const Color(0xFFEA580C) : _maroon;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 56),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: warnaLatar, shape: BoxShape.circle),
            child: Icon(icon, size: 44, color: warnaIkon),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          judul,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 8),
        Text(
          pesan,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.45),
        ),
        if (labelAksi != null && onAksi != null) ...[
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: onAksi,
                style: FilledButton.styleFrom(
                  backgroundColor: _maroon,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: Icon(gagal ? Icons.refresh_rounded : Icons.arrow_forward_rounded, size: 20),
                label: Text(labelAksi!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

enum StateJenis { kosong, gagal }
