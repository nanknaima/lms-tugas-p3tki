import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart';
import '../../models/kelas_guru.dart';
import '../../models/penugasan.dart';
import '../../models/pertemuan_online.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import '../../widgets/penugasan_field.dart';

/// Halaman "Pertemuan Online" guru — daftar sesi (Zoom/Google Meet/lainnya)
/// yang dijadwalkan, form buat sesi baru, dan pembatalan sesi terjadwal.
class GuruPertemuanOnlineScreen extends StatefulWidget {
  const GuruPertemuanOnlineScreen({super.key});

  @override
  State<GuruPertemuanOnlineScreen> createState() => _GuruPertemuanOnlineScreenState();
}

class _GuruPertemuanOnlineScreenState extends State<GuruPertemuanOnlineScreen> {
  List<PertemuanOnline> _items = [];
  List<KelasGuru> _kelasList = [];
  int? _kelasFilter;
  bool _loading = true;
  String? _error;

  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _loadKelasFilter();
    _load();
    // Status Batalkan/"selesai" dihitung backend dari jam sekarang — segarkan diam-diam tiap 30 detik (sama seperti web).
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _loadKelasFilter() async {
    try {
      final res = await ApiClient.instance.dio.get('/guru/kelas');
      final list = (res.data['data'] as List).map((e) => KelasGuru.fromJson(e)).toList();
      if (mounted) setState(() => _kelasList = list);
    } catch (_) {
      // Filter kelas opsional — biarkan daftar tetap tampil tanpa filter bila gagal dimuat.
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final res = await ApiClient.instance.dio.get(
        '/guru/pertemuan-online',
        queryParameters: {if (_kelasFilter != null) 'kelas_id': _kelasFilter},
      );
      final list = (res.data['data']['data'] as List).map((e) => PertemuanOnline.fromJson(e)).toList();
      if (!mounted) return;
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      if (silent || !mounted) return;
      setState(() {
        _error = 'Gagal memuat pertemuan online.';
        _loading = false;
      });
    }
  }

  Future<void> _edit(PertemuanOnline item) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormPertemuanSheet(edit: item),
    );
    if (berhasil == true) _load();
  }

  Future<void> _hapus(PertemuanOnline item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Pertemuan'),
        content: Text('Hapus pertemuan "${item.judul}" dari riwayat?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (konfirmasi != true) return;
    try {
      await ApiClient.instance.dio.delete('/guru/pertemuan-online/${item.id}');
      _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus pertemuan.')));
      }
    }
  }

  /// Status di backend cuma 3: terjadwal, terlaksana, batal (lihat migration
  /// pertemuan_online) — bukan berlangsung/selesai/dibatalkan seperti versi
  /// lama fungsi ini, yang jadi dead code karena tidak pernah cocok.
  Color _warnaStatus(String status) {
    switch (status) {
      case 'terjadwal':
        return Colors.blue;
      case 'terlaksana':
        return Colors.green;
      case 'batal':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _batalkan(PertemuanOnline item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Pertemuan'),
        content: Text('Batalkan pertemuan "${item.judul}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Batalkan')),
        ],
      ),
    );
    if (konfirmasi != true) return;
    try {
      await ApiClient.instance.dio.post('/guru/pertemuan-online/${item.id}/batalkan');
      _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membatalkan pertemuan.')));
      }
    }
  }

  Future<void> _bukaFormTambah() async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FormPertemuanSheet(),
    );
    if (berhasil == true) _load();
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
          Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 0), child: const PageHeading('Pertemuan Online')),
          if (_kelasList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: DropdownButtonFormField<int?>(
                value: _kelasFilter,
                decoration: const InputDecoration(labelText: 'Filter Kelas', border: OutlineInputBorder(), isDense: true),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Semua Kelas')),
                  ..._kelasList.map((k) => DropdownMenuItem(value: k.id, child: Text('${k.namaKelas} (${k.paket})'))),
                ],
                onChanged: (v) {
                  setState(() => _kelasFilter = v);
                  _load();
                },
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
                        : _items.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(child: Text('Belum ada pertemuan online.', style: TextStyle(color: Colors.grey))),
                                ],
                              )
                            : ListView.separated(
                          padding: const EdgeInsets.all(12),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final p = _items[i];
                            final warna = _warnaStatus(p.status);
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(p.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: warna.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: warna),
                                          ),
                                          child: Text(p.status, style: TextStyle(color: warna, fontSize: 11)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${p.platform} · ${p.tanggal} · ${p.jamMulai}–${p.jamSelesai}',
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(onPressed: () => _edit(p), child: const Text('Edit')),
                                        // "Batalkan" hanya untuk yang masih terjadwal DAN belum lewat jam selesai.
                                        if (p.status == 'terjadwal' && !p.sudahSelesai)
                                          TextButton(
                                            onPressed: () => _batalkan(p),
                                            child: const Text('Batalkan', style: TextStyle(color: Colors.red)),
                                          ),
                                        TextButton(
                                          onPressed: () => _hapus(p),
                                          child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                    ),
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

/// Form buat pertemuan online baru dalam bottom sheet
/// (POST /guru/pertemuan-online).
class _FormPertemuanSheet extends StatefulWidget {
  const _FormPertemuanSheet({this.edit});

  /// Bila diisi, form berjalan dalam mode edit (PUT) — mapel/kelas, platform, dan link tidak bisa diubah.
  final PertemuanOnline? edit;

  @override
  State<_FormPertemuanSheet> createState() => _FormPertemuanSheetState();
}

class _FormPertemuanSheetState extends State<_FormPertemuanSheet> {
  final _judulCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  final _agendaCtrl = TextEditingController();
  Penugasan? _penugasan;
  String _platform = 'zoom';
  DateTime _tanggal = DateTime.now();
  TimeOfDay? _jamMulai;
  TimeOfDay? _jamSelesai;
  bool _saving = false;

  bool get _isEdit => widget.edit != null;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    if (e != null) {
      _judulCtrl.text = e.judul;
      _agendaCtrl.text = e.agenda ?? '';
      _platform = e.platform;
      _linkCtrl.text = e.linkMeeting;
      _tanggal = DateTime.tryParse(e.tanggal)?.toLocal() ?? DateTime.now();
      TimeOfDay? parse(String v) {
        final parts = v.split(':');
        if (parts.length < 2) return null;
        return TimeOfDay(hour: int.tryParse(parts[0]) ?? 0, minute: int.tryParse(parts[1]) ?? 0);
      }

      _jamMulai = parse(e.jamMulai);
      _jamSelesai = parse(e.jamSelesai);
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _linkCtrl.dispose();
    _agendaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final baru = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (baru != null) setState(() => _tanggal = baru);
  }

  Future<void> _pilihJam(bool mulai) async {
    final baru = await showTimePicker(
      context: context,
      initialTime: (mulai ? _jamMulai : _jamSelesai) ?? TimeOfDay.now(),
    );
    if (baru == null) return;
    setState(() {
      if (mulai) {
        _jamMulai = baru;
      } else {
        _jamSelesai = baru;
      }
    });
  }

  String _formatJam(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _simpan() async {
    final judul = _judulCtrl.text.trim();
    final link = _linkCtrl.text.trim();
    if (judul.isEmpty || (!_isEdit && (link.isEmpty || _penugasan == null)) || _jamMulai == null || _jamSelesai == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mapel & kelas, judul, link, dan jam wajib diisi.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await ApiClient.instance.dio.put('/guru/pertemuan-online/${widget.edit!.id}', data: {
          'judul': judul,
          'tanggal': DateFormat('yyyy-MM-dd').format(_tanggal),
          'jam_mulai': _formatJam(_jamMulai!),
          'jam_selesai': _formatJam(_jamSelesai!),
          'agenda': _agendaCtrl.text.trim(),
        });
        if (mounted) Navigator.pop(context, true);
        return;
      }
      await ApiClient.instance.dio.post('/guru/pertemuan-online', data: {
        'penugasan_id': _penugasan!.id,
        'judul': judul,
        'platform': _platform,
        'link_meeting': link,
        'tanggal': DateFormat('yyyy-MM-dd').format(_tanggal),
        'jam_mulai': _formatJam(_jamMulai!),
        'jam_selesai': _formatJam(_jamSelesai!),
        'agenda': _agendaCtrl.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _saving = false);
      var pesan = _isEdit ? 'Gagal menyimpan perubahan.' : 'Gagal membuat pertemuan.';
      if (e is DioException && e.response?.data is Map) {
        final errors = e.response?.data['errors'];
        if (errors is Map && errors.isNotEmpty && errors.values.first is List) {
          pesan = (errors.values.first as List).first.toString();
        } else if (e.response?.data['message'] is String) {
          pesan = e.response?.data['message'];
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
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
            Text(_isEdit ? 'Edit Pertemuan Online' : 'Buat Pertemuan Online', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            if (!_isEdit) PenugasanField(onChanged: (p) => setState(() => _penugasan = p)),
            const SizedBox(height: 8),
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            if (!_isEdit) ...[
            DropdownButtonFormField<String>(
              value: _platform,
              decoration: const InputDecoration(labelText: 'Platform', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'zoom', child: Text('Zoom')),
                DropdownMenuItem(value: 'google_meet', child: Text('Google Meet')),
                DropdownMenuItem(value: 'lainnya', child: Text('Lainnya')),
              ],
              onChanged: (v) => setState(() => _platform = v ?? 'zoom'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _linkCtrl,
              decoration: const InputDecoration(labelText: 'Link Meeting', border: OutlineInputBorder()),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 12),
            ],
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal', border: OutlineInputBorder()),
                child: Text(DateFormat('dd/MM/yyyy').format(_tanggal)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pilihJam(true),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Jam Mulai', border: OutlineInputBorder()),
                      child: Text(_jamMulai != null ? _formatJam(_jamMulai!) : '--:--'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _pilihJam(false),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Jam Selesai', border: OutlineInputBorder()),
                      child: Text(_jamSelesai != null ? _formatJam(_jamSelesai!) : '--:--'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _agendaCtrl,
              decoration: const InputDecoration(labelText: 'Agenda', border: OutlineInputBorder()),
              maxLines: 3,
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
