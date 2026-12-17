import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/absensi.dart';
import '../../models/mapel.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Halaman "Absensi" murid — ringkasan hadir/izin/sakit/alpa + daftar riwayat
/// absensi dari GET /murid/absensi.
class AbsensiScreen extends StatefulWidget {
  const AbsensiScreen({super.key});

  @override
  State<AbsensiScreen> createState() => _AbsensiScreenState();
}

class _AbsensiScreenState extends State<AbsensiScreen> {
  List<AbsensiMurid> _items = [];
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
      final res = await ApiClient.instance.dio.get('/murid/absensi');
      final list = (res.data['data'] as List).map((e) => AbsensiMurid.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat data absensi.';
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat data absensi.')),
        );
      }
    }
  }

  String _formatTanggal(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final dd = dt.day.toString().padLeft(2, '0');
      final mm = dt.month.toString().padLeft(2, '0');
      return '$dd/$mm/${dt.year}';
    } catch (_) {
      return iso;
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'hadir':
        return Colors.green;
      case 'izin':
        return Colors.blue;
      case 'sakit':
        return Colors.orange;
      case 'alpa':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hadir = _items.where((e) => e.status == 'hadir').length;
    final izin = _items.where((e) => e.status == 'izin').length;
    final sakit = _items.where((e) => e.status == 'sakit').length;
    final alpa = _items.where((e) => e.status == 'alpa').length;

    return Scaffold(
      appBar: const MuridAppBar(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final terkirim = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            builder: (_) => const _AjukanIzinSheet(),
          );
          if (terkirim == true) _load();
        },
        icon: const Icon(Icons.edit_note),
        label: const Text('Ajukan Izin/Sakit'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const PageHeading('Absensi'),
                  Row(
                    children: [
                      Expanded(child: _StatChip(label: 'Hadir', value: hadir, color: Colors.green)),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Izin', value: izin, color: Colors.blue)),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Sakit', value: sakit, color: Colors.orange)),
                      const SizedBox(width: 8),
                      Expanded(child: _StatChip(label: 'Alpa', value: alpa, color: Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
                    )
                  else if (_items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text('Belum ada data absensi.', style: TextStyle(color: Colors.grey)),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final item = _items[i];
                        final warna = _warnaStatus(item.status);
                        return Card(
                          child: ListTile(
                            title: Text(item.mapelNama ?? '-', style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(_formatTanggal(item.tanggal), style: const TextStyle(fontSize: 12)),
                                if (item.keterangan != null && item.keterangan!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      item.keterangan!,
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ),
                              ],
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: warna.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: warna),
                              ),
                              child: Text(
                                item.status.toUpperCase(),
                                style: TextStyle(color: warna, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}

/// Kartu kecil ringkasan jumlah per status absensi (Hadir/Izin/Sakit/Alpa).
class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: color, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Form ajukan izin/sakit sendiri (POST /murid/absensi) — murid TIDAK BOLEH
/// mengajukan status "hadir"/"alpa", keduanya hanya dari guru/sistem.
class _AjukanIzinSheet extends StatefulWidget {
  const _AjukanIzinSheet();

  @override
  State<_AjukanIzinSheet> createState() => _AjukanIzinSheetState();
}

class _AjukanIzinSheetState extends State<_AjukanIzinSheet> {
  List<Mapel> _mapelList = [];
  bool _loadingMapel = true;
  int? _mapelId;
  DateTime _tanggal = DateTime.now();
  String _status = 'izin';
  final _keteranganController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMapel();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _loadMapel() async {
    try {
      final res = await ApiClient.instance.dio.get('/murid/mapel');
      final list = (res.data['data'] as List).map((e) => Mapel.fromJson(e)).toList();
      setState(() {
        _mapelList = list;
        _loadingMapel = false;
      });
    } catch (_) {
      setState(() => _loadingMapel = false);
    }
  }

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (dipilih != null) setState(() => _tanggal = dipilih);
  }

  Future<void> _submit() async {
    if (_mapelId == null) {
      setState(() => _error = 'Pilih mata pelajaran terlebih dahulu.');
      return;
    }
    if (_keteranganController.text.trim().isEmpty) {
      setState(() => _error = 'Alasan wajib diisi.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final tgl =
          '${_tanggal.year}-${_tanggal.month.toString().padLeft(2, '0')}-${_tanggal.day.toString().padLeft(2, '0')}';
      await ApiClient.instance.dio.post('/murid/absensi', data: {
        'mapel_id': _mapelId,
        'tanggal': tgl,
        'status': _status,
        'keterangan': _keteranganController.text.trim(),
      });
      if (mounted) Navigator.of(context).pop(true);
    } on DioException catch (e) {
      setState(() => _error = e.response?.data?['message'] ?? 'Gagal mengajukan izin/sakit.');
    } catch (_) {
      setState(() => _error = 'Gagal mengajukan izin/sakit.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ajukan Izin/Sakit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            _loadingMapel
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<int>(
                    initialValue: _mapelId,
                    decoration: const InputDecoration(labelText: 'Mata Pelajaran', border: OutlineInputBorder()),
                    items: _mapelList
                        .map((m) => DropdownMenuItem(value: m.id, child: Text(m.namaMapel)))
                        .toList(),
                    onChanged: (v) => setState(() => _mapelId = v),
                  ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Tanggal', border: OutlineInputBorder()),
                child: Text(
                  '${_tanggal.day.toString().padLeft(2, '0')}/${_tanggal.month.toString().padLeft(2, '0')}/${_tanggal.year}',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Izin'),
                    value: 'izin',
                    groupValue: _status,
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Sakit'),
                    value: 'sakit',
                    groupValue: _status,
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _keteranganController,
              decoration: const InputDecoration(labelText: 'Alasan (wajib diisi)', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Mengirim...' : 'Ajukan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
