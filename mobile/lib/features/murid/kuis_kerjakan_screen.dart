import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../models/kuis.dart';

/// Halaman pengerjaan kuis murid — satu soal per layar, jawaban otomatis
/// tersimpan (POST /murid/kuis/{id}/jawab) setiap kali dipilih/diisi, lalu
/// POST /murid/kuis/{id}/submit di soal terakhir. Backend tidak mengembalikan
/// skor, jadi layar selesai hanya menampilkan konfirmasi submit.
class KuisKerjakanScreen extends StatefulWidget {
  const KuisKerjakanScreen({super.key, required this.kuisId});

  final int kuisId;

  @override
  State<KuisKerjakanScreen> createState() => _KuisKerjakanScreenState();
}

class _KuisKerjakanScreenState extends State<KuisKerjakanScreen> {
  Kuis? _kuis;
  List<SoalKuis> _soal = [];
  final Map<int, String> _jawaban = {};
  final Map<int, TextEditingController> _textCtrls = {};
  bool _loading = true;
  bool _submitting = false;
  bool _selesai = false;
  int _index = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _textCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/murid/kuis/${widget.kuisId}/mulai');
      final data = res.data['data'];
      final soal = (data['soal'] as List).map((e) => SoalKuis.fromJson(e)).toList();
      setState(() {
        _kuis = Kuis.fromJson(data['kuis']);
        _soal = soal;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat soal kuis.';
        _loading = false;
      });
    }
  }

  Future<void> _simpanJawaban(int soalId, String jawaban) async {
    try {
      await ApiClient.instance.dio.post('/murid/kuis/${widget.kuisId}/jawab', data: {
        'soal_id': soalId,
        'jawaban': jawaban,
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan jawaban, coba lagi.')),
        );
      }
    }
  }

  void _pilihJawaban(SoalKuis soal, String jawaban) {
    setState(() => _jawaban[soal.id] = jawaban);
    _simpanJawaban(soal.id, jawaban);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await ApiClient.instance.dio.post('/murid/kuis/${widget.kuisId}/submit');
      setState(() {
        _submitting = false;
        _selesai = true;
      });
    } catch (_) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim kuis, coba lagi.')),
        );
      }
    }
  }

  Widget _buildJawabanInput(SoalKuis soal) {
    switch (soal.tipe) {
      case 'pilihan_ganda':
        final opsi = soal.opsi ?? [];
        return Column(
          children: opsi.map((o) {
            return RadioListTile<String>(
              title: Text(o),
              value: o,
              groupValue: _jawaban[soal.id],
              activeColor: const Color(0xFF0D9488),
              onChanged: (v) {
                if (v != null) _pilihJawaban(soal, v);
              },
            );
          }).toList(),
        );
      case 'benar_salah':
        return Column(
          children: ['Benar', 'Salah'].map((o) {
            return RadioListTile<String>(
              title: Text(o),
              value: o,
              groupValue: _jawaban[soal.id],
              activeColor: const Color(0xFF0D9488),
              onChanged: (v) {
                if (v != null) _pilihJawaban(soal, v);
              },
            );
          }).toList(),
        );
      case 'esai':
        final ctrl = _textCtrls.putIfAbsent(soal.id, () => TextEditingController(text: _jawaban[soal.id] ?? ''));
        return TextFormField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Tulis jawaban Anda...'),
          onChanged: (v) => _jawaban[soal.id] = v,
        );
      case 'isian_singkat':
      default:
        final ctrl = _textCtrls.putIfAbsent(soal.id, () => TextEditingController(text: _jawaban[soal.id] ?? ''));
        return TextFormField(
          controller: ctrl,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Jawaban singkat...'),
          onChanged: (v) => _jawaban[soal.id] = v,
        );
    }
  }

  void _next() {
    final soal = _soal[_index];
    final isText = soal.tipe == 'isian_singkat' || soal.tipe == 'esai';
    final jawabanText = _jawaban[soal.id];
    if (isText && jawabanText != null && jawabanText.isNotEmpty) {
      _simpanJawaban(soal.id, jawabanText);
    }
    if (_index < _soal.length - 1) {
      setState(() => _index++);
    }
  }

  void _prev() {
    if (_index > 0) setState(() => _index--);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kuis')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kuis')),
        body: Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
      );
    }
    if (_selesai) {
      return Scaffold(
        appBar: AppBar(title: Text(_kuis?.judul ?? 'Kuis')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF0D9488), size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Kuis berhasil disubmit.',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Jawaban Anda telah tersimpan. Hasil penilaian akan diumumkan oleh guru.',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
                  child: const Text('Kembali', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_soal.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(_kuis?.judul ?? 'Kuis')),
        body: const Center(child: Text('Kuis ini belum memiliki soal.', style: TextStyle(color: Colors.grey))),
      );
    }

    final soal = _soal[_index];
    final isLast = _index == _soal.length - 1;

    return Scaffold(
      appBar: AppBar(title: Text(_kuis?.judul ?? 'Kuis')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Soal ${_index + 1}/${_soal.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: (_index + 1) / _soal.length,
                    color: const Color(0xFF0D9488),
                    backgroundColor: Colors.grey.shade200,
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(soal.pertanyaan, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    _buildJawabanInput(soal),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_index > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _prev,
                        child: const Text('Sebelumnya'),
                      ),
                    ),
                  if (_index > 0) const SizedBox(width: 12),
                  Expanded(
                    child: isLast
                        ? ElevatedButton(
                            onPressed: _submitting ? null : _submit,
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
                            child: _submitting
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Selesai', style: TextStyle(color: Colors.white)),
                          )
                        : ElevatedButton(
                            onPressed: _next,
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
                            child: const Text('Selanjutnya', style: TextStyle(color: Colors.white)),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
