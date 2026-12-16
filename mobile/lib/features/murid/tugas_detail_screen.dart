import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api_client.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Detail tugas murid + kirim/batalkan jawaban — versi mobile dari
/// /murid/tugas/[id] di web. Memakai endpoint yang sama:
/// GET /murid/tugas/{id}, POST /murid/tugas/{id}/submit (jawaban teks dan/atau
/// berkas), DELETE /murid/tugas/{id}/submission.
class MuridTugasDetailScreen extends StatefulWidget {
  const MuridTugasDetailScreen({super.key, required this.tugasId});

  final int tugasId;

  @override
  State<MuridTugasDetailScreen> createState() => _MuridTugasDetailScreenState();
}

class _MuridTugasDetailScreenState extends State<MuridTugasDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  final _jawabanCtrl = TextEditingController();
  XFile? _berkas;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _jawabanCtrl.dispose();
    super.dispose();
  }

  String _pesanError(Object e, String fallback) {
    if (e is DioException && e.response?.data is Map) {
      final data = e.response!.data as Map;
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty && errors.values.first is List) {
        return (errors.values.first as List).first.toString();
      }
      if (data['message'] is String) return data['message'];
    }
    return fallback;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/murid/tugas/${widget.tugasId}');
      final data = Map<String, dynamic>.from(res.data['data']);
      setState(() {
        _data = data;
        _jawabanCtrl.text = (data['submission']?['jawaban'] ?? '').toString();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = _pesanError(e, 'Gagal memuat detail tugas.');
        _loading = false;
      });
    }
  }

  Future<void> _pilihBerkas() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _berkas = picked);
  }

  Future<void> _kirim() async {
    if (_jawabanCtrl.text.trim().isEmpty && _berkas == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi jawaban atau lampirkan file.')));
      return;
    }
    setState(() => _mengirim = true);
    try {
      final form = FormData.fromMap({
        if (_jawabanCtrl.text.trim().isNotEmpty) 'jawaban': _jawabanCtrl.text.trim(),
        if (_berkas != null) 'file': await MultipartFile.fromFile(_berkas!.path, filename: _berkas!.name),
      });
      await ApiClient.instance.dio.post('/murid/tugas/${widget.tugasId}/submit', data: form);
      _berkas = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tugas berhasil dikumpulkan.')));
      }
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_pesanError(e, 'Gagal mengirim tugas.'))));
      }
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  Future<void> _batalkan() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Pengiriman'),
        content: const Text('Batalkan pengiriman tugas ini? Anda bisa mengirim ulang setelahnya.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Batalkan')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiClient.instance.dio.delete('/murid/tugas/${widget.tugasId}/submission');
      _jawabanCtrl.clear();
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_pesanError(e, 'Gagal membatalkan pengiriman.'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    final sub = d?['submission'] as Map<String, dynamic>?;
    final dinilai = sub?['status'] == 'dinilai';
    return Scaffold(
      appBar: const MuridAppBar(),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || d == null
              ? Center(child: Text(_error ?? 'Tugas tidak ditemukan.', style: const TextStyle(color: Colors.grey)))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      PageHeading((d['judul'] ?? '-').toString()),
                      Text('${d['mapel'] ?? '-'} · Deadline: ${d['deadline']}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      if (d['lewat_deadline'] == true)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Deadline sudah lewat — pengiriman ditandai terlambat.',
                              style: TextStyle(fontSize: 12, color: Colors.red)),
                        ),
                      const SizedBox(height: 12),
                      Text((d['instruksi'] ?? '').toString()),
                      const SizedBox(height: 16),
                      if (sub != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(dinilai ? 'Sudah dinilai' : 'Sudah dikumpulkan (menunggu nilai)',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                if (sub['nilai'] != null) Text('Nilai: ${sub['nilai']}'),
                                if (sub['feedback'] != null && sub['feedback'].toString().isNotEmpty)
                                  Text('Feedback guru: ${sub['feedback']}'),
                                if (sub['file_url'] != null) const Text('Berkas terlampir.'),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (!dinilai) ...[
                        TextField(
                          controller: _jawabanCtrl,
                          maxLines: 5,
                          decoration: const InputDecoration(labelText: 'Jawaban', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _mengirim ? null : _pilihBerkas,
                          icon: const Icon(Icons.attach_file),
                          label: Text(_berkas?.name ?? 'Lampirkan Gambar'),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: _mengirim ? null : _kirim,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                          child: Text(_mengirim ? 'Mengirim...' : (sub == null ? 'Kumpulkan' : 'Kirim Ulang'),
                              style: const TextStyle(color: Colors.white)),
                        ),
                        if (sub != null)
                          TextButton(
                            onPressed: _batalkan,
                            child: const Text('Batalkan Pengiriman', style: TextStyle(color: Colors.red)),
                          ),
                      ],
                    ],
                  ),
                ),
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}
