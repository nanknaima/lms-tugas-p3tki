import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;

class _RekapNilai {
  _RekapNilai({required this.muridNama, this.muridNis, required this.totalSkor});
  final String muridNama;
  final String? muridNis;
  final num totalSkor;

  factory _RekapNilai.fromJson(Map<String, dynamic> json) => _RekapNilai(
        muridNama: json['murid']?['nama'] ?? '-',
        muridNis: json['murid']?['nis'],
        totalSkor: json['total_skor'] ?? 0,
      );
}

class _EsaiPending {
  _EsaiPending({
    required this.id,
    required this.muridNama,
    this.muridNis,
    required this.pertanyaan,
    required this.jawaban,
  });
  final int id;
  final String muridNama;
  final String? muridNis;
  final String pertanyaan;
  final String jawaban;

  factory _EsaiPending.fromJson(Map<String, dynamic> json) => _EsaiPending(
        id: json['id'],
        muridNama: json['murid']?['nama'] ?? '-',
        muridNis: json['murid']?['nis'],
        pertanyaan: json['soal']?['pertanyaan'] ?? '-',
        jawaban: json['jawaban'] ?? '-',
      );
}

/// "Hasil & Nilai Esai" — rekap total skor per murid (poin pilihan ganda dkk
/// sudah otomatis terjumlah lewat auto-grading saat murid submit kuis, lihat
/// KuisKerjakanController@submit) + daftar jawaban esai yang masih perlu
/// dinilai manual oleh guru (esai memang tidak bisa dinilai otomatis).
class GuruKuisHasilScreen extends StatefulWidget {
  const GuruKuisHasilScreen({super.key, required this.kuisId, required this.judulKuis});

  final int kuisId;
  final String judulKuis;

  @override
  State<GuruKuisHasilScreen> createState() => _GuruKuisHasilScreenState();
}

class _GuruKuisHasilScreenState extends State<GuruKuisHasilScreen> {
  List<_RekapNilai> _rekap = [];
  List<_EsaiPending> _esaiPending = [];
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
      final res = await ApiClient.instance.dio.get('/guru/kuis/${widget.kuisId}/hasil');
      final data = res.data['data'];
      setState(() {
        _rekap = (data['rekap_nilai'] as List).map((e) => _RekapNilai.fromJson(e)).toList();
        _esaiPending = (data['esai_pending'] as List).map((e) => _EsaiPending.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat hasil kuis.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.grey)))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      PageHeading('Hasil Kuis: ${widget.judulKuis}'),
                      if (_esaiPending.isNotEmpty) ...[
                        const Text('Nilai Esai (menunggu penilaian)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        ..._esaiPending.map((e) => _EsaiCard(esai: e, onGraded: _load)),
                        const SizedBox(height: 20),
                      ],
                      const Text('Rekap Total Nilai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 8),
                      if (_rekap.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(child: Text('Belum ada murid yang mengerjakan.', style: TextStyle(color: Colors.grey))),
                        )
                      else
                        ..._rekap.map((r) => Card(
                              child: ListTile(
                                title: Text(r.muridNama, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: r.muridNis != null ? Text('NIS: ${r.muridNis}') : null,
                                trailing: Text(
                                  r.totalSkor.toString(),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF731B24), fontSize: 16),
                                ),
                              ),
                            )),
                    ],
                  ),
                ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: GuruBottomNav.tanpaTab),
    );
  }
}

class _EsaiCard extends StatefulWidget {
  const _EsaiCard({required this.esai, required this.onGraded});
  final _EsaiPending esai;
  final VoidCallback onGraded;

  @override
  State<_EsaiCard> createState() => _EsaiCardState();
}

class _EsaiCardState extends State<_EsaiCard> {
  final _skorCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _skorCtrl.dispose();
    super.dispose();
  }

  Future<void> _nilai() async {
    final skor = num.tryParse(_skorCtrl.text.trim());
    if (skor == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Skor harus berupa angka.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiClient.instance.dio.post('/guru/jawaban-kuis/${widget.esai.id}/grade', data: {'skor': skor});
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
    final e = widget.esai;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${e.muridNama}${e.muridNis != null ? ' (${e.muridNis})' : ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(e.pertanyaan, style: const TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 6),
            Text(e.jawaban, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              children: [
                SizedBox(
                  width: 90,
                  child: TextField(
                    controller: _skorCtrl,
                    decoration: const InputDecoration(labelText: 'Skor', isDense: true, border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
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
