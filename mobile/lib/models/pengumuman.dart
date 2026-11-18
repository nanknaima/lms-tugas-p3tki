class Pengumuman {
  final int id;
  final String judul;
  final String? gambarUrl;
  final bool pinned;
  final bool badgeBaru;
  final String? konten;

  Pengumuman({
    required this.id,
    required this.judul,
    this.gambarUrl,
    required this.pinned,
    required this.badgeBaru,
    this.konten,
  });

  factory Pengumuman.fromJson(Map<String, dynamic> json) => Pengumuman(
        id: json['id'],
        judul: json['judul'],
        gambarUrl: json['gambar_url'],
        pinned: json['pinned'] ?? false,
        badgeBaru: json['badge_baru'] ?? false,
        konten: json['konten'],
      );
}
