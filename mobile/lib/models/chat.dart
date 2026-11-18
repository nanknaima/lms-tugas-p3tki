/// Model chat personal (DM) antar akun LMS mana pun — dari GET /chat/kontak &
/// GET/POST /chat/{id}. Beda dari forum Diskusi per-mapel yang publik. Kontak
/// yang muncul otomatis mengikuti hubungan sekolah (lihat backend
/// ChatController): murid<->guru pengajar, murid<->murid sekelas, guru<->guru bebas.
class ChatKontak {
  final int id;
  final String nama;
  final String? avatarUrl;
  final String peran;
  final String? pesanTerakhir;
  final DateTime? waktuTerakhir;
  final int belumDibaca;

  ChatKontak({
    required this.id,
    required this.nama,
    this.avatarUrl,
    required this.peran,
    this.pesanTerakhir,
    this.waktuTerakhir,
    this.belumDibaca = 0,
  });

  factory ChatKontak.fromJson(Map<String, dynamic> json) => ChatKontak(
        id: json['id'],
        nama: json['nama'] ?? '-',
        avatarUrl: json['avatar_url'],
        peran: json['peran'] ?? '',
        pesanTerakhir: json['pesan_terakhir'],
        waktuTerakhir: json['waktu_terakhir'] != null ? DateTime.tryParse(json['waktu_terakhir']) : null,
        belumDibaca: json['belum_dibaca'] ?? 0,
      );
}

class ChatMessage {
  final int id;
  final int pengirimId;
  // null kalau pesan sudah "dihapus untuk semua orang".
  final String? pesan;
  final bool pinned;
  final DateTime? dibacaAt;
  final DateTime? dihapusUntukSemuaAt;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.pengirimId,
    required this.pesan,
    this.pinned = false,
    this.dibacaAt,
    this.dihapusUntukSemuaAt,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'],
        pengirimId: json['pengirim_id'],
        pesan: json['pesan'],
        pinned: json['pinned'] ?? false,
        dibacaAt: json['dibaca_at'] != null ? DateTime.tryParse(json['dibaca_at']) : null,
        dihapusUntukSemuaAt: json['dihapus_untuk_semua_at'] != null ? DateTime.tryParse(json['dihapus_untuk_semua_at']) : null,
        createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      );
}
