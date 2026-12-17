import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/kuis_guru.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import 'kuis_hasil_screen.dart';

/// Halaman detail kuis guru — daftar soal (read-only) + form tambah soal
/// baru (POST /guru/kuis/{id}/soal).
class GuruKuisDetailScreen extends StatefulWidget {
  const GuruKuisDetailScreen({super.key, required this.kuisId});

  final int kuisId;

  @override
  State<GuruKuisDetailScreen> createState() => _GuruKuisDetailScreenState();
}

class _GuruKuisDetailScreenState extends State<GuruKuisDetailScreen> {
  KuisGuru? _kuis;
  List<SoalKuisGuru> _soal = [];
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
      final res = await ApiClient.instance.dio.get('/guru/kuis/${widget.kuisId}');
      final data = res.data['data'];
      final soal = (data['soal'] as List? ?? []).map((e) => SoalKuisGuru.fromJson(e)).toList();
      setState(() {
        _kuis = KuisGuru.fromJson(data);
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

  String _labelTipe(String tipe) {
    switch (tipe) {
      case 'pilihan_ganda':
        return 'Pilihan Ganda';
      case 'benar_salah':
        return 'Benar/Salah';
      case 'isian_singkat':
        return 'Isian Singkat';
      case 'esai':
        return 'Esai';
      default:
        return tipe;
    }
  }

  Future<void> _bukaFormTambahSoal() async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormSoalSheet(kuisId: widget.kuisId),
    );
    if (berhasil == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormTambahSoal,
        backgroundColor: const Color(0xFF731B24),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Soal', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(child: PageHeading(_kuis?.judul ?? 'Detail Kuis')),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => GuruKuisHasilScreen(kuisId: widget.kuisId, judulKuis: _kuis?.judul ?? 'Kuis'),
                  )),
                  icon: const Icon(Icons.grading_outlined, size: 18),
                  label: const Text('Hasil & Nilai Esai'),
                ),
              ],
            ),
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
                        : _soal.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(child: Text('Kuis ini belum memiliki soal.', style: TextStyle(color: Colors.grey))),
                                ],
                              )
                            : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: _soal.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final s = _soal[i];
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${i + 1}. ${s.pertanyaan}',
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        Text('${s.poin} poin', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(_labelTipe(s.tipe), style: const TextStyle(fontSize: 12, color: Color(0xFF731B24))),
                                    if (s.opsi != null && s.opsi!.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      ...s.opsi!.map((o) => Text('• $o', style: const TextStyle(fontSize: 13))),
                                    ],
                                    if (s.jawabanBenar != null) ...[
                                      const SizedBox(height: 6),
                                      Text('Jawaban benar: ${s.jawabanBenar}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: GuruBottomNav.tanpaTab),
    );
  }
}

/// Form tambah satu butir soal dalam bottom sheet (POST /guru/kuis/{id}/soal).
class _FormSoalSheet extends StatefulWidget {
  const _FormSoalSheet({required this.kuisId});

  final int kuisId;

  @override
  State<_FormSoalSheet> createState() => _FormSoalSheetState();
}

class _FormSoalSheetState extends State<_FormSoalSheet> {
  final _pertanyaanCtrl = TextEditingController();
  final _jawabanCtrl = TextEditingController();
  final _poinCtrl = TextEditingController(text: '10');
  final List<TextEditingController> _opsiCtrls = [TextEditingController(), TextEditingController()];
  String _tipe = 'pilihan_ganda';
  bool _saving = false;

  @override
  void dispose() {
    _pertanyaanCtrl.dispose();
    _jawabanCtrl.dispose();
    _poinCtrl.dispose();
    for (final c in _opsiCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _tambahOpsi() => setState(() => _opsiCtrls.add(TextEditingController()));

  void _hapusOpsi(int i) {
    if (_opsiCtrls.length <= 2) return;
    setState(() {
      _opsiCtrls[i].dispose();
      _opsiCtrls.removeAt(i);
    });
  }

  Future<void> _simpan() async {
    final pertanyaan = _pertanyaanCtrl.text.trim();
    final poin = int.tryParse(_poinCtrl.text.trim());
    if (pertanyaan.isEmpty || poin == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pertanyaan dan poin wajib diisi.')));
      return;
    }
    final opsi = _opsiCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    if (_tipe == 'pilihan_ganda' && opsi.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Minimal 2 opsi untuk pilihan ganda.')));
      return;
    }
    final jawabanBenar = _jawabanCtrl.text.trim();
    if (_tipe != 'esai' && jawabanBenar.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Jawaban benar wajib diisi.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiClient.instance.dio.post('/guru/kuis/${widget.kuisId}/soal', data: {
        'pertanyaan': pertanyaan,
        'tipe': _tipe,
        if (_tipe == 'pilihan_ganda') 'opsi': opsi,
        if (_tipe != 'esai') 'jawaban_benar': jawabanBenar,
        'poin': poin,
      });
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menambah soal.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tambah Soal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            TextField(
              controller: _pertanyaanCtrl,
              decoration: const InputDecoration(labelText: 'Pertanyaan', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _tipe,
              decoration: const InputDecoration(labelText: 'Tipe Soal', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'pilihan_ganda', child: Text('Pilihan Ganda')),
                DropdownMenuItem(value: 'benar_salah', child: Text('Benar/Salah')),
                DropdownMenuItem(value: 'isian_singkat', child: Text('Isian Singkat')),
                DropdownMenuItem(value: 'esai', child: Text('Esai')),
              ],
              onChanged: (v) => setState(() {
                _tipe = v ?? 'pilihan_ganda';
                _jawabanCtrl.clear();
              }),
            ),
            if (_tipe == 'pilihan_ganda') ...[
              const SizedBox(height: 12),
              const Text('Opsi Jawaban', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              ..._opsiCtrls.asMap().entries.map((entry) {
                final i = entry.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: entry.value,
                          decoration: InputDecoration(
                            labelText: 'Opsi ${i + 1}',
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_opsiCtrls.length > 2)
                        IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => _hapusOpsi(i)),
                    ],
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _tambahOpsi,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Opsi'),
                ),
              ),
              const SizedBox(height: 4),
            ],
            if (_tipe == 'benar_salah') ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _jawabanCtrl.text.isNotEmpty ? _jawabanCtrl.text : null,
                decoration: const InputDecoration(labelText: 'Jawaban Benar', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'Benar', child: Text('Benar')),
                  DropdownMenuItem(value: 'Salah', child: Text('Salah')),
                ],
                onChanged: (v) => setState(() => _jawabanCtrl.text = v ?? ''),
              ),
            ] else if (_tipe != 'esai') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _jawabanCtrl,
                decoration: InputDecoration(
                  labelText: _tipe == 'pilihan_ganda' ? 'Jawaban Benar (sesuai salah satu opsi)' : 'Jawaban Benar',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _poinCtrl,
              decoration: const InputDecoration(labelText: 'Poin', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, false),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _simpan,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
