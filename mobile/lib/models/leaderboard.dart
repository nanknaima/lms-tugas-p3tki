/// Papan peringkat kuis di kelas murid sendiri — dari GET /murid/leaderboard.
/// "Poin" = akumulasi skor kuis (lihat backend LeaderboardController).
class LeaderboardEntry {
  final int muridId;
  final String nama;
  final String? avatarUrl;
  final int poin;
  final int peringkat;

  LeaderboardEntry({
    required this.muridId,
    required this.nama,
    this.avatarUrl,
    required this.poin,
    required this.peringkat,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => LeaderboardEntry(
        muridId: json['murid_id'],
        nama: json['nama'] ?? '-',
        avatarUrl: json['avatar_url'],
        poin: json['poin'] ?? 0,
        peringkat: json['peringkat'] ?? 0,
      );
}

class Leaderboard {
  final int poinSaya;
  final int? peringkatSaya;
  final int totalMurid;
  final List<LeaderboardEntry> top;

  Leaderboard({required this.poinSaya, this.peringkatSaya, required this.totalMurid, required this.top});

  factory Leaderboard.fromJson(Map<String, dynamic> json) => Leaderboard(
        poinSaya: json['poin_saya'] ?? 0,
        peringkatSaya: json['peringkat_saya'],
        totalMurid: json['total_murid'] ?? 0,
        top: (json['top'] as List).map((e) => LeaderboardEntry.fromJson(e)).toList(),
      );
}
