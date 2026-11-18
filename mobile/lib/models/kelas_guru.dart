/// Model kelas yang diampu guru beserta roster murid — dari GET /guru/kelas.
class KelasGuru {
  final int id;
  final String namaKelas;
  final String paket;
  final String tingkat;
  final List<MuridRingkas> murid;

  KelasGuru({
    required this.id,
    required this.namaKelas,
    required this.paket,
    required this.tingkat,
    required this.murid,
  });

  factory KelasGuru.fromJson(Map<String, dynamic> json) => KelasGuru(
        id: json['id'],
        namaKelas: json['nama_kelas'],
        paket: json['paket'],
        tingkat: json['tingkat'],
        murid: json['murid'] != null
            ? (json['murid'] as List).map((e) => MuridRingkas.fromJson(e)).toList()
            : [],
      );
}

/// Ringkasan satu murid dalam roster kelas (nested di dalam KelasGuru, field
/// `murid` pada response GET /guru/kelas).
class MuridRingkas {
  final int userId;
  final String nama;
  final String? nis;

  MuridRingkas({
    required this.userId,
    required this.nama,
    this.nis,
  });

  factory MuridRingkas.fromJson(Map<String, dynamic> json) => MuridRingkas(
        userId: json['user_id'],
        nama: json['user']['nama'],
        nis: json['user']['nis'],
      );
}
