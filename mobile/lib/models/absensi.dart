/// Model catatan absensi murid — dari GET /murid/absensi.
class AbsensiMurid {
  final int id;
  final int mapelId;
  final String tanggal;
  final String status; // hadir | izin | sakit | alpa
  final String? keterangan;
  final String? mapelNama;

  AbsensiMurid({
    required this.id,
    required this.mapelId,
    required this.tanggal,
    required this.status,
    this.keterangan,
    this.mapelNama,
  });

  factory AbsensiMurid.fromJson(Map<String, dynamic> json) => AbsensiMurid(
        id: json['id'],
        mapelId: json['mapel_id'],
        tanggal: json['tanggal'],
        status: json['status'],
        keterangan: json['keterangan'],
        mapelNama: json['mapel']?['nama_mapel'],
      );
}
