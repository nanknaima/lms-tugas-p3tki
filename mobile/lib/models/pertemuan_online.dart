class PertemuanOnline {
  final int id;
  final String judul;
  final String platform; // zoom | google_meet | lainnya
  final String linkMeeting;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String? agenda;
  final String status;
  final bool joinAktif;
  final bool sudahSelesai;

  PertemuanOnline({
    required this.id,
    required this.judul,
    required this.platform,
    required this.linkMeeting,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    this.agenda,
    required this.status,
    required this.joinAktif,
    this.sudahSelesai = false,
  });

  factory PertemuanOnline.fromJson(Map<String, dynamic> json) => PertemuanOnline(
        id: json['id'],
        judul: json['judul'],
        platform: json['platform'],
        linkMeeting: json['link_meeting'] ?? '',
        tanggal: json['tanggal'],
        jamMulai: json['jam_mulai'],
        jamSelesai: json['jam_selesai'],
        agenda: json['agenda'],
        status: json['status'],
        joinAktif: json['join_aktif'] ?? false,
        sudahSelesai: json['sudah_selesai'] ?? false,
      );
}
