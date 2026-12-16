import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/api_client.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;

/// Halaman detail tugas guru — daftar submission murid + form penilaian
/// (nilai + feedback) per submission, mengikuti alur SubmissionRow di Web
/// (guru/tugas/[id]/page.tsx).
class GuruTugasDetailScreen extends StatefulWidget {
  const GuruTugasDetailScreen({super.key, required this.tugasId});

  final int tugasId;

  @override
  State<GuruTugasDetailScreen> createState() => _GuruTugasDetailScreenState();
}

/// Satu submission murid untuk sebuah tugas — dari
/// GET /guru/tugas/{id}/submissions.
class _SubmissionTugas {
  final int id;
  final String muridNama;
  final String? muridNis;
  final String? fileUrl;
  final String? jawaban;
  final num? nilai;
  final String? feedback;
  final String status;
  final String? submittedAt;

  _SubmissionTugas({
    required this.id,
    required this.muridNama,
    this.muridNis,
    this.fileUrl,
    this.jawaban,
    this.nilai,
    this.feedback,
    required this.status,
    this.submittedAt,
  });

  factory _SubmissionTugas.fromJson(Map<String, dynamic> json) => _SubmissionTugas(
        id: json['id'],
        muridNama: json['murid']?['nama'] ?? '-',
        muridNis: json['murid']?['nis'],
        fileUrl: json['file_url'],
        jawaban: json['jawaban'],
        nilai: json['nilai'],
        feedback: json['feedback'],
        status: json['status'] ?? '-',
        submittedAt: json['submitted_at'],
      );
}

class _GuruTugasDetailScreenState extends State<GuruTugasDetailScreen> {
  List<_SubmissionTugas> _submissions = [];
  String? _judulTugas;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiClient.instance.dio.get('/guru/tugas/${widget.tugasId}'),
        ApiClient.instance.dio.get('/guru/tugas/${widget.tugasId}/submissions'),
      ]);
      final detail = results[0].data['data'];
      final list = (results[1].data['data'] as List).map((e) => _SubmissionTugas.fromJson(e)).toList();
      setState(() {
        _judulTugas = detail is Map ? detail['judul'] : null;
        _submissions = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat submission.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PageHeading(_judulTugas ?? 'Penilaian Tugas'),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _error != null
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
                            ],
                          )
                        : _submissions.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(
                                    child: Text('Belum ada murid yang mengumpulkan.', style: TextStyle(color: Colors.grey)),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(12),
                                itemCount: _submissions.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, i) => _SubmissionCard(submission: _submissions[i], onGraded: _load),
                              ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: GuruBottomNav.tanpaTab),
    );
  }
}

/// Kartu satu submission murid + form input nilai & feedback.
class _SubmissionCard extends StatefulWidget {
  const _SubmissionCard({required this.submission, required this.onGraded});

  final _SubmissionTugas submission;
  final VoidCallback onGraded;

  @override
  State<_SubmissionCard> createState() => _SubmissionCardState();
}

class _SubmissionCardState extends State<_SubmissionCard> {
  late final TextEditingController _nilaiCtrl;
  late final TextEditingController _feedbackCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nilaiCtrl = TextEditingController(text: widget.submission.nilai?.toString() ?? '');
    _feedbackCtrl = TextEditingController(text: widget.submission.feedback ?? '');
  }

  @override
  void dispose() {
    _nilaiCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  Future<void> _bukaFile(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak bisa membuka file ini.')));
    }
  }

  Future<void> _nilai() async {
    final nilai = num.tryParse(_nilaiCtrl.text.trim());
    if (nilai == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nilai harus berupa angka.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiClient.instance.dio.post('/guru/submissions/${widget.submission.id}/grade', data: {
        'nilai': nilai,
        'feedback': _feedbackCtrl.text.trim(),
      });
      widget.onGraded();
    } catch (_) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan nilai.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.submission;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${s.muridNama}${s.muridNis != null ? ' (${s.muridNis})' : ''}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              s.status == 'terlambat' ? '⚠️ Dikumpulkan terlambat' : 'Dikumpulkan tepat waktu',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            if (s.fileUrl != null)
              TextButton(
                onPressed: () => _bukaFile(s.fileUrl!),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                child: const Text('Unduh file jawaban', style: TextStyle(color: Color(0xFF731B24), fontSize: 13)),
              ),
            if (s.jawaban != null && s.jawaban!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(s.jawaban!, style: const TextStyle(fontSize: 13)),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 70,
                  child: TextField(
                    controller: _nilaiCtrl,
                    decoration: const InputDecoration(labelText: 'Nilai', isDense: true, border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _feedbackCtrl,
                    decoration: const InputDecoration(labelText: 'Feedback', isDense: true, border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                _saving
                    ? const SizedBox(
                        height: 32,
                        width: 32,
                        child: Padding(padding: EdgeInsets.all(6), child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : ElevatedButton(
                        onPressed: _nilai,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                        child: const Text('Simpan', style: TextStyle(color: Colors.white)),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
