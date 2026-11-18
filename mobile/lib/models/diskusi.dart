/// Model komentar diskusi per mapel — dari GET/POST /diskusi.
class Diskusi {
  final int id;
  final int mapelId;
  final int userId;
  final String pesan;
  final String createdAt;
  final DiskusiUserRingkas user;
  final List<DiskusiReaksiRingkas> reaksiSummary;

  Diskusi({
    required this.id,
    required this.mapelId,
    required this.userId,
    required this.pesan,
    required this.createdAt,
    required this.user,
    this.reaksiSummary = const [],
  });

  factory Diskusi.fromJson(Map<String, dynamic> json) => Diskusi(
        id: json['id'],
        mapelId: json['mapel_id'],
        userId: json['user_id'],
        pesan: json['pesan'],
        createdAt: json['created_at'],
        user: DiskusiUserRingkas.fromJson(json['user']),
        reaksiSummary: json['reaksi_summary'] != null
            ? (json['reaksi_summary'] as List).map((e) => DiskusiReaksiRingkas.fromJson(e)).toList()
            : const [],
      );

  /// Salinan komentar ini dengan reaksi diperbarui (dipakai setelah toggle reaksi).
  Diskusi copyWithReaksi(List<DiskusiReaksiRingkas> reaksi) => Diskusi(
        id: id,
        mapelId: mapelId,
        userId: userId,
        pesan: pesan,
        createdAt: createdAt,
        user: user,
        reaksiSummary: reaksi,
      );
}

/// Ringkasan data user penulis komentar (nested di dalam Diskusi).
class DiskusiUserRingkas {
  final int id;
  final String nama;
  final String? avatarUrl;
  final String role;

  DiskusiUserRingkas({
    required this.id,
    required this.nama,
    this.avatarUrl,
    required this.role,
  });

  factory DiskusiUserRingkas.fromJson(Map<String, dynamic> json) => DiskusiUserRingkas(
        id: json['id'],
        nama: json['nama'],
        avatarUrl: json['avatar_url'],
        role: json['role'],
      );
}

/// Ringkasan reaksi emoji pada satu komentar (emoji, jumlah, & apakah user ini bereaksi).
class DiskusiReaksiRingkas {
  final String emoji;
  final int count;
  final bool reacted;

  DiskusiReaksiRingkas({
    required this.emoji,
    required this.count,
    required this.reacted,
  });

  factory DiskusiReaksiRingkas.fromJson(Map<String, dynamic> json) => DiskusiReaksiRingkas(
        emoji: json['emoji'],
        count: json['count'],
        reacted: json['reacted'] ?? false,
      );
}
