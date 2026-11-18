/// Model kuis per mapel — dari GET /murid/kuis & GET /murid/kuis/{id}/mulai.
class Kuis {
  final int id;
  final int mapelId;
  final int guruId;
  final int kelasId;
  final String judul;
  final int durasiMenit;
  final int totalSoal;
  final bool randomSoal;
  final String mulai;
  final String selesai;

  Kuis({
    required this.id,
    required this.mapelId,
    required this.guruId,
    required this.kelasId,
    required this.judul,
    required this.durasiMenit,
    required this.totalSoal,
    required this.randomSoal,
    required this.mulai,
    required this.selesai,
  });

  factory Kuis.fromJson(Map<String, dynamic> json) => Kuis(
        id: json['id'],
        mapelId: json['mapel_id'],
        guruId: json['guru_id'],
        kelasId: json['kelas_id'],
        judul: json['judul'],
        durasiMenit: json['durasi_menit'],
        totalSoal: json['total_soal'] ?? 0,
        randomSoal: json['random_soal'] ?? false,
        mulai: json['mulai'],
        selesai: json['selesai'],
      );

  DateTime get mulaiDate => DateTime.parse(mulai);
  DateTime get selesaiDate => DateTime.parse(selesai);
}

/// Model satu butir soal kuis — dari data.soal pada GET /murid/kuis/{id}/mulai.
class SoalKuis {
  final int id;
  final String pertanyaan;
  final String tipe; // pilihan_ganda | benar_salah | isian_singkat | esai
  final List<String>? opsi;
  final int poin;

  SoalKuis({
    required this.id,
    required this.pertanyaan,
    required this.tipe,
    this.opsi,
    required this.poin,
  });

  factory SoalKuis.fromJson(Map<String, dynamic> json) => SoalKuis(
        id: json['id'],
        pertanyaan: json['pertanyaan'],
        tipe: json['tipe'],
        opsi: json['opsi'] != null ? List<String>.from(json['opsi']) : null,
        poin: json['poin'],
      );
}
