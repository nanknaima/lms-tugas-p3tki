class AppUser {
  final int id;
  final String nama;
  final String email;
  final String role; // admin | guru | murid — mobile hanya dipakai Guru & Murid
  final String? nis;
  final String? nip;
  final String? avatarUrl;
  final String? bio;
  final String? noHp;
  // Hanya terisi untuk role murid — lihat GET /auth/me (eager load murid_profile.kelas).
  final String? paket;
  final String? kelasNama;
  // Hanya terisi untuk role guru — lihat GET /auth/me (eager load guru_profile.mapel).
  // Satu guru hanya diampu ke satu mapel (lihat GuruProfile: PK = user_id).
  final String? mapelNama;
  final String? mapelKode;

  AppUser({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.nis,
    this.nip,
    this.avatarUrl,
    this.bio,
    this.noHp,
    this.paket,
    this.kelasNama,
    this.mapelNama,
    this.mapelKode,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    // Backend mengembalikan relasi Eloquent dalam snake_case (murid_profile,
    // guru_profile), BUKAN camelCase nama method-nya — sempat salah diasumsikan
    // camelCase sebelumnya sehingga paket/kelasNama selalu null.
    final muridProfile = json['murid_profile'] as Map<String, dynamic>?;
    final guruProfile = json['guru_profile'] as Map<String, dynamic>?;
    final mapel = guruProfile?['mapel'] as Map<String, dynamic>?;
    return AppUser(
      id: json['id'],
      nama: json['nama'],
      email: json['email'],
      role: json['role'],
      nis: json['nis'],
      nip: json['nip'],
      avatarUrl: json['avatar_url'],
      bio: json['bio'],
      noHp: json['no_hp'],
      paket: muridProfile?['paket'],
      kelasNama: (muridProfile?['kelas'] as Map<String, dynamic>?)?['nama_kelas'],
      mapelNama: mapel?['nama_mapel'],
      mapelKode: mapel?['kode'],
    );
  }

  bool get isGuru => role == 'guru';
  bool get isMurid => role == 'murid';
}
