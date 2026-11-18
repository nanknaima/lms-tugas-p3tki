/// Model kuis milik guru — dari GET /guru/kuis & GET /guru/kuis/{id}.
class KuisGuru {
  final int id;
  final int kelasId;
  final String judul;
  final int durasiMenit;
  final int? totalSoal;
  final int? soalCount;
  final String mulai;
  final String selesai;
  final String? namaMapel;

  KuisGuru({
    required this.id,
    required this.kelasId,
    required this.judul,
    required this.durasiMenit,
    this.totalSoal,
    this.soalCount,
    required this.mulai,
    required this.selesai,
    this.namaMapel,
  });

  factory KuisGuru.fromJson(Map<String, dynamic> json) => KuisGuru(
        id: json['id'],
        kelasId: json['kelas_id'],
        judul: json['judul'],
        durasiMenit: json['durasi_menit'],
        totalSoal: json['total_soal'],
        soalCount: json['soal_count'],
        mulai: json['mulai'],
        selesai: json['selesai'],
        namaMapel: json['mapel']?['nama_mapel'],
      );

  /// Jumlah soal yang ditampilkan di daftar — pakai soal_count (jumlah
  /// aktual butir soal yang sudah dibuat) bila tersedia, jatuh ke total_soal
  /// sebagai fallback.
  int get jumlahSoal => soalCount ?? totalSoal ?? 0;
}

/// Model satu butir soal kuis milik guru — dari field `soal` pada GET
/// /guru/kuis/{id} & body POST /guru/kuis/{id}/soal.
class SoalKuisGuru {
  final int id;
  final String pertanyaan;
  final String tipe; // pilihan_ganda | benar_salah | isian_singkat | esai
  final List<String>? opsi;
  final String? jawabanBenar;
  final int poin;

  SoalKuisGuru({
    required this.id,
    required this.pertanyaan,
    required this.tipe,
    this.opsi,
    this.jawabanBenar,
    required this.poin,
  });

  factory SoalKuisGuru.fromJson(Map<String, dynamic> json) => SoalKuisGuru(
        id: json['id'],
        pertanyaan: json['pertanyaan'],
        tipe: json['tipe'],
        opsi: json['opsi'] != null ? List<String>.from(json['opsi']) : null,
        jawabanBenar: json['jawaban_benar'],
        poin: json['poin'],
      );
}
