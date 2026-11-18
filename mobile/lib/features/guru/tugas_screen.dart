import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart';
import '../../models/penugasan.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import '../../widgets/penugasan_field.dart';

/// Halaman "Kelola Tugas" guru — daftar tugas yang dibuat guru beserta
/// jumlah murid yang sudah mengumpulkan, plus form tambah tugas baru.
/// Detail penilaian per submission ada di GuruTugasDetailScreen
/// (tugas_detail_screen.dart).
class GuruTugasScreen extends StatefulWidget {
  const GuruTugasScreen({super.key});

  @override
  State<GuruTugasScreen> createState() => _GuruTugasScreenState();
}

/// Ringkasan satu tugas pada daftar — dari GET /guru/tugas.
class _TugasGuru {
  final int id;
  final String judul;
  final String deadline;
  final int submittedCount;
  final String? namaMapel;

  _TugasGuru({required this.id, required this.judul, required this.deadline, required this.submittedCount, this.namaMapel});

  factory _TugasGuru.fromJson(Map<String, dynamic> json) => _TugasGuru(
        id: json['id'],
        judul: json['judul'],
        deadline: json['deadline'],
        submittedCount: json['submitted_count'] ?? 0,
        namaMapel: json['mapel']?['nama_mapel'],
      );
}

class _GuruTugasScreenState extends State<GuruTugasScreen> {
  List<_TugasGuru> _items = [];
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
      final res = await ApiClient.instance.dio.get('/guru/tugas');
      final list = (res.data['data']['data'] as List).map((e) => _TugasGuru.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat tugas.';
        _loading = false;
      });
    }
  }

  String _formatDeadline(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return iso;
    }
  }

  Future<void> _hapus(_TugasGuru item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: Text('Hapus tugas "${item.judul}"? Seluruh submission murid juga akan terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (konfirmasi != true) return;
    try {
      await ApiClient.instance.dio.delete('/guru/tugas/${item.id}');
      setState(() => _items = _items.where((e) => e.id != item.id).toList());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus tugas.')));
      }
    }
  }

  Future<void> _bukaFormTambah() async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FormTugasSheet(),
    );
    if (berhasil == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambah,
        backgroundColor: const Color(0xFF0D9488),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: PageHeading('Kelola Tugas')),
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
                        : _items.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(child: Text('Belum ada tugas.', style: TextStyle(color: Colors.grey))),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(12),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final t = _items[i];
                                  return Card(
                                    child: ListTile(
                                      leading: const Icon(Icons.assignment, color: Color(0xFF0D9488)),
                                      title: Text(t.judul),
                                      subtitle: Text(
                                        '${t.namaMapel != null ? "${t.namaMapel} · " : ""}Deadline: ${_formatDeadline(t.deadline)} · ${t.submittedCount} terkumpul',
                                      ),
                                      trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _hapus(t)),
                                      onTap: () => context.push('/guru/tugas/${t.id}'),
                                    ),
                                  );
                                },
                              ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: 3),
    );
  }
}

/// Form tambah tugas baru dalam bottom sheet (POST /guru/tugas).
class _FormTugasSheet extends StatefulWidget {
  const _FormTugasSheet();

  @override
  State<_FormTugasSheet> createState() => _FormTugasSheetState();
}

class _FormTugasSheetState extends State<_FormTugasSheet> {
  final _judulCtrl = TextEditingController();
  final _instruksiCtrl = TextEditingController();
  Penugasan? _penugasan;
  DateTime? _deadline;
  bool _saving = false;

  @override
  void dispose() {
    _judulCtrl.dispose();
    _instruksiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihDeadline() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (tanggal == null || !mounted) return;
    final jam = await showTimePicker(
      context: context,
      initialTime: _deadline != null ? TimeOfDay.fromDateTime(_deadline!) : TimeOfDay.now(),
    );
    if (jam == null) return;
    setState(() => _deadline = DateTime(tanggal.year, tanggal.month, tanggal.day, jam.hour, jam.minute));
  }

  Future<void> _simpan() async {
    final judul = _judulCtrl.text.trim();
    if (judul.isEmpty || _penugasan == null || _deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mapel & kelas, judul, dan deadline wajib diisi.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiClient.instance.dio.post('/guru/tugas', data: {
        'penugasan_id': _penugasan!.id,
        'judul': judul,
        'instruksi': _instruksiCtrl.text.trim(),
        'deadline': _deadline!.toIso8601String(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menambah tugas.')));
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
            const Text('Tambah Tugas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            PenugasanField(onChanged: (p) => setState(() => _penugasan = p)),
            const SizedBox(height: 8),
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _instruksiCtrl,
              decoration: const InputDecoration(labelText: 'Instruksi', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pilihDeadline,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Deadline', border: OutlineInputBorder()),
                child: Text(
                  _deadline != null ? DateFormat('dd/MM/yyyy HH:mm').format(_deadline!) : 'Pilih tanggal & jam',
                ),
              ),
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
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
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
