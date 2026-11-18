/// Model materi pembelajaran per mapel — dari GET /murid/materi.
class Materi {
  final int id;
  final int mapelId;
  final int guruId;
  final String judul;
  final String tipe; // pdf | video | link | teks | ppt | docx | gambar
  final String? fileUrl;
  final String? deskripsi;
  final String createdAt;

  Materi({
    required this.id,
    required this.mapelId,
    required this.guruId,
    required this.judul,
    required this.tipe,
    this.fileUrl,
    this.deskripsi,
    required this.createdAt,
  });

  factory Materi.fromJson(Map<String, dynamic> json) => Materi(
        id: json['id'],
        mapelId: json['mapel_id'],
        guruId: json['guru_id'],
        judul: json['judul'],
        tipe: json['tipe'],
        fileUrl: json['file_url'],
        deskripsi: json['deskripsi'],
        createdAt: json['created_at'],
      );
}
