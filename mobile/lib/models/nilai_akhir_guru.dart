import 'json_util.dart';

/// Model baris nilai akhir seorang murid dari sudut pandang guru — dari
/// GET /guru/nilai-akhir & hasil POST hitung / PUT update.
class NilaiAkhirGuru {
  final int id;
  final int muridId;
  final num nilaiTugas;
  final num nilaiKuis;
  final num nilaiAbsensi;
  final num nilaiUjian;
  final num nilaiAkhir;
  final String statusKelulusan; // lulus | tidak_lulus | pending
  final String? catatanGuru;
  final bool? rekomendasiGuruLulus;
  final bool verifiedByAdmin;
  final bool dikirimKeAdmin;
  final bool dirilisKeMurid;
  final MuridNilaiRingkas murid;

  NilaiAkhirGuru({
    required this.id,
    required this.muridId,
    required this.nilaiTugas,
    required this.nilaiKuis,
    required this.nilaiAbsensi,
    required this.nilaiUjian,
    required this.nilaiAkhir,
    required this.statusKelulusan,
    this.catatanGuru,
    this.rekomendasiGuruLulus,
    required this.verifiedByAdmin,
    this.dikirimKeAdmin = false,
    required this.dirilisKeMurid,
    required this.murid,
  });

  factory NilaiAkhirGuru.fromJson(Map<String, dynamic> json) => NilaiAkhirGuru(
        id: json['id'],
        muridId: json['murid_id'],
        nilaiTugas: jsonNum(json['nilai_tugas']),
        nilaiKuis: jsonNum(json['nilai_kuis']),
        nilaiAbsensi: jsonNum(json['nilai_absensi']),
        nilaiUjian: jsonNum(json['nilai_ujian']),
        nilaiAkhir: jsonNum(json['nilai_akhir']),
        statusKelulusan: json['status_kelulusan'] ?? 'pending',
        catatanGuru: json['catatan_guru'],
        rekomendasiGuruLulus: json['rekomendasi_guru_lulus'] == null ? null : jsonBool(json['rekomendasi_guru_lulus']),
        verifiedByAdmin: jsonBool(json['verified_by_admin']),
        dikirimKeAdmin: json['dikirim_ke_admin_at'] != null,
        dirilisKeMurid: jsonBool(json['dirilis_ke_murid']),
        murid: MuridNilaiRingkas.fromJson(json['murid']),
      );
}

/// Ringkasan data murid (nested di dalam NilaiAkhirGuru, field `murid`).
class MuridNilaiRingkas {
  final int id;
  final String nama;
  final String? nis;

  MuridNilaiRingkas({required this.id, required this.nama, this.nis});

  factory MuridNilaiRingkas.fromJson(Map<String, dynamic> json) => MuridNilaiRingkas(
        id: json['id'],
        nama: json['nama'],
        nis: json['nis'],
      );
}
