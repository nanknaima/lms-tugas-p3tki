import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart';
import '../../models/kuis_guru.dart';
import '../../models/penugasan.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import '../../widgets/penugasan_field.dart';

/// Halaman "Kuis" guru — daftar kuis yang dibuat guru + form tambah kuis
/// baru. Kelola soal per kuis ada di GuruKuisDetailScreen
/// (kuis_detail_screen.dart).
class GuruKuisScreen extends StatefulWidget {
  const GuruKuisScreen({super.key});

  @override
  State<GuruKuisScreen> createState() => _GuruKuisScreenState();
}

class _GuruKuisScreenState extends State<GuruKuisScreen> {
  List<KuisGuru> _items = [];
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
      final res = await ApiClient.instance.dio.get('/guru/kuis');
      final list = (res.data['data']['data'] as List).map((e) => KuisGuru.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat kuis.';
        _loading = false;
      });
    }
  }

  Future<void> _hapus(KuisGuru item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Kuis'),
        content: Text('Hapus kuis "${item.judul}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (konfirmasi != true) return;
    try {
      await ApiClient.instance.dio.delete('/guru/kuis/${item.id}');
      setState(() => _items = _items.where((e) => e.id != item.id).toList());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus kuis.')));
      }
    }
  }

  Future<void> _bukaFormTambah() async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FormKuisSheet(),
    );
    if (berhasil == true) _load();
  }

  String _formatTanggal(String iso) {
    try {
      return DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambah,
        backgroundColor: const Color(0xFF731B24),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: PageHeading('Kuis')),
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
                                  Center(child: Text('Belum ada kuis.', style: TextStyle(color: Colors.grey))),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(12),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final k = _items[i];
                                  return Card(
                                    child: ListTile(
                                      leading: const Icon(Icons.quiz, color: Color(0xFF731B24)),
                                      title: Text(k.judul),
                                      subtitle: Text(
                                        '${k.namaMapel != null ? "${k.namaMapel} · " : ""}${k.durasiMenit} menit · ${k.jumlahSoal} soal\n'
                                        '${_formatTanggal(k.mulai)} – ${_formatTanggal(k.selesai)}',
                                      ),
                                      isThreeLine: true,
                                      trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _hapus(k)),
                                      onTap: () => context.push('/guru/kuis/${k.id}'),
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

/// Form tambah kuis baru dalam bottom sheet (POST /guru/kuis).
class _FormKuisSheet extends StatefulWidget {
  const _FormKuisSheet();

  @override
  State<_FormKuisSheet> createState() => _FormKuisSheetState();
}

class _FormKuisSheetState extends State<_FormKuisSheet> {
  final _judulCtrl = TextEditingController();
  final _durasiCtrl = TextEditingController(text: '30');
  Penugasan? _penugasan;
  bool _randomSoal = false;
  DateTime? _mulai;
  DateTime? _selesai;
  bool _saving = false;

  @override
  void dispose() {
    _judulCtrl.dispose();
    _durasiCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihWaktu(bool mulai) async {
    final awal = mulai ? _mulai : _selesai;
    final tanggal = await showDatePicker(
      context: context,
      initialDate: awal ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (tanggal == null || !mounted) return;
    final jam = await showTimePicker(
      context: context,
      initialTime: awal != null ? TimeOfDay.fromDateTime(awal) : TimeOfDay.now(),
    );
    if (jam == null) return;
    final hasil = DateTime(tanggal.year, tanggal.month, tanggal.day, jam.hour, jam.minute);
    setState(() {
      if (mulai) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
    });
  }

  Future<void> _simpan() async {
    final judul = _judulCtrl.text.trim();
    final durasi = int.tryParse(_durasiCtrl.text.trim());
    if (judul.isEmpty || durasi == null || _penugasan == null || _mulai == null || _selesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mapel & kelas, judul, durasi, dan waktu wajib diisi.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ApiClient.instance.dio.post('/guru/kuis', data: {
        'penugasan_id': _penugasan!.id,
        'judul': judul,
        'durasi_menit': durasi,
        'random_soal': _randomSoal,
        'mulai': _mulai!.toIso8601String(),
        'selesai': _selesai!.toIso8601String(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menambah kuis.')));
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
            const Text('Tambah Kuis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            PenugasanField(onChanged: (p) => setState(() => _penugasan = p)),
            const SizedBox(height: 8),
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durasiCtrl,
              decoration: const InputDecoration(labelText: 'Durasi (menit)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Acak urutan soal'),
              value: _randomSoal,
              activeColor: const Color(0xFF731B24),
              onChanged: (v) => setState(() => _randomSoal = v),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _pilihWaktu(true),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Mulai', border: OutlineInputBorder()),
                child: Text(_mulai != null ? DateFormat('dd/MM/yyyy HH:mm').format(_mulai!) : 'Pilih tanggal & jam'),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _pilihWaktu(false),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Selesai', border: OutlineInputBorder()),
                child: Text(_selesai != null ? DateFormat('dd/MM/yyyy HH:mm').format(_selesai!) : 'Pilih tanggal & jam'),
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
