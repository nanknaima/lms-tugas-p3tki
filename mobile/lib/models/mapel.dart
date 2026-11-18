/// Model mata pelajaran murid — dari GET /murid/mapel & GET /murid/mapel/{id}.
class Mapel {
  final int id;
  final String namaMapel;
  final String kode;
  final String paket;
  final GuruRingkas? guru;
  final int? jumlahPeserta;
  final String? periodeAkademik;

  Mapel({
    required this.id,
    required this.namaMapel,
    required this.kode,
    required this.paket,
    this.guru,
    this.jumlahPeserta,
    this.periodeAkademik,
  });

  factory Mapel.fromJson(Map<String, dynamic> json) => Mapel(
        id: json['id'],
        namaMapel: json['nama_mapel'],
        kode: json['kode'],
        paket: json['paket'],
        guru: json['guru'] != null ? GuruRingkas.fromJson(json['guru']) : null,
        jumlahPeserta: json['jumlah_peserta'],
        periodeAkademik: json['periode_akademik'],
      );
}

/// Ringkasan data guru pengampu mapel (nested di dalam response /murid/mapel).
class GuruRingkas {
  final int userId;
  final String? noHp;
  final GuruUserRingkas user;

  GuruRingkas({
    required this.userId,
    this.noHp,
    required this.user,
  });

  factory GuruRingkas.fromJson(Map<String, dynamic> json) => GuruRingkas(
        userId: json['user_id'],
        noHp: json['no_hp'],
        user: GuruUserRingkas.fromJson(json['user']),
      );
}

/// Ringkasan data user guru (nested di dalam GuruRingkas).
class GuruUserRingkas {
  final int id;
  final String nama;
  final String? avatarUrl;

  GuruUserRingkas({
    required this.id,
    required this.nama,
    this.avatarUrl,
  });

  factory GuruUserRingkas.fromJson(Map<String, dynamic> json) => GuruUserRingkas(
        id: json['id'],
        nama: json['nama'],
        avatarUrl: json['avatar_url'],
      );
}
