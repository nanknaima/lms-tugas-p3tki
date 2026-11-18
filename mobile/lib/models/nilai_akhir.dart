import 'json_util.dart';

/// Model nilai akhir murid per mapel — dari GET /murid/nilai-akhir.
/// Backend hanya mengembalikan baris yang sudah dirilis guru.
class NilaiAkhirMurid {
  final int id;
  final int mapelId;
  final String? mapelNama;
  final num nilaiTugas;
  final num nilaiKuis;
  final num nilaiAbsensi;
  final num nilaiUjian;
  final num nilaiAkhir;
  final String statusKelulusan; // lulus | tidak_lulus | pending
  final String? catatanGuru;

  NilaiAkhirMurid({
    required this.id,
    required this.mapelId,
    this.mapelNama,
    required this.nilaiTugas,
    required this.nilaiKuis,
    required this.nilaiAbsensi,
    required this.nilaiUjian,
    required this.nilaiAkhir,
    required this.statusKelulusan,
    this.catatanGuru,
  });

  factory NilaiAkhirMurid.fromJson(Map<String, dynamic> json) => NilaiAkhirMurid(
        id: json['id'],
        mapelId: json['mapel_id'],
        mapelNama: json['mapel']?['nama_mapel'],
        nilaiTugas: jsonNum(json['nilai_tugas']),
        nilaiKuis: jsonNum(json['nilai_kuis']),
        nilaiAbsensi: jsonNum(json['nilai_absensi']),
        nilaiUjian: jsonNum(json['nilai_ujian']),
        nilaiAkhir: jsonNum(json['nilai_akhir']),
        statusKelulusan: json['status_kelulusan'],
        catatanGuru: json['catatan_guru'],
      );
}
