/// Satu penugasan yang SUDAH diklaim guru — dari GET /guru/penugasan.
/// Guru bisa punya banyak baris ini sekaligus (mengampu beberapa mapel &
/// kelas), beda dari model lama yang mengasumsikan 1 guru = 1 mapel.
class Penugasan {
  final int id;
  final int mapelId;
  final String namaMapel;
  final int kelasId;
  final String namaKelas;
  final String paket;

  Penugasan({
    required this.id,
    required this.mapelId,
    required this.namaMapel,
    required this.kelasId,
    required this.namaKelas,
    required this.paket,
  });

  factory Penugasan.fromJson(Map<String, dynamic> json) => Penugasan(
        id: json['id'],
        mapelId: json['mapel_id'],
        namaMapel: json['mapel']?['nama_mapel'] ?? '-',
        kelasId: json['kelas_id'],
        namaKelas: json['kelas']?['nama_kelas'] ?? '-',
        paket: json['kelas']?['paket'] ?? '-',
      );

  String get label => '$namaMapel — $namaKelas';
}

/// Satu kombinasi (mapel, kelas) yang BELUM diambil guru manapun — dari
/// GET /guru/penugasan/tersedia. Dipakai untuk menampilkan pilihan klaim.
class PenugasanTersedia {
  final int mapelId;
  final String namaMapel;
  final String kodeMapel;
  final int kelasId;
  final String namaKelas;
  final String paket;
  final String tingkat;

  PenugasanTersedia({
    required this.mapelId,
    required this.namaMapel,
    required this.kodeMapel,
    required this.kelasId,
    required this.namaKelas,
    required this.paket,
    required this.tingkat,
  });

  factory PenugasanTersedia.fromJson(Map<String, dynamic> json) => PenugasanTersedia(
        mapelId: json['mapel_id'],
        namaMapel: json['nama_mapel'],
        kodeMapel: json['kode_mapel'],
        kelasId: json['kelas_id'],
        namaKelas: json['nama_kelas'],
        paket: json['paket'],
        tingkat: json['tingkat'],
      );

  String get label => '$namaMapel — $namaKelas';
}
