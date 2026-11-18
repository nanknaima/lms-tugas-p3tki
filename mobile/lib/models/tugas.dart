import 'json_util.dart';

class TugasRingkas {
  final int id;
  final String judul;
  final String deadline;
  final String status; // belum | terlambat | dinilai | terlewat
  final num? nilai;

  TugasRingkas({
    required this.id,
    required this.judul,
    required this.deadline,
    required this.status,
    this.nilai,
  });

  factory TugasRingkas.fromJson(Map<String, dynamic> json) => TugasRingkas(
        id: json['id'],
        judul: json['judul'],
        deadline: json['deadline'],
        status: json['status'],
        nilai: jsonNumOrNull(json['nilai']),
      );
}
