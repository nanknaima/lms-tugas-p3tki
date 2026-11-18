/// Model materi pembelajaran milik guru — dari GET/POST/PUT /guru/materi.
class MateriGuru {
  final int id;
  final int mapelId;
  final int guruId;
  final int? kelasId;
  final String? kelasNama;
  final String? namaMapel;
  final String judul;
  final String tipe; // pdf | video | link | teks | ppt | docx | gambar
  final String? fileUrl;
  final String? deskripsi;
  final String createdAt;

  MateriGuru({
    required this.id,
    required this.mapelId,
    required this.guruId,
    this.kelasId,
    this.kelasNama,
    this.namaMapel,
    required this.judul,
    required this.tipe,
    this.fileUrl,
    this.deskripsi,
    required this.createdAt,
  });

  factory MateriGuru.fromJson(Map<String, dynamic> json) => MateriGuru(
        id: json['id'],
        mapelId: json['mapel_id'],
        guruId: json['guru_id'],
        kelasId: json['kelas_id'],
        kelasNama: json['kelas']?['nama_kelas'],
        namaMapel: json['mapel']?['nama_mapel'],
        judul: json['judul'],
        tipe: json['tipe'],
        fileUrl: json['file_url'],
        deskripsi: json['deskripsi'],
        createdAt: json['created_at'],
      );
}
