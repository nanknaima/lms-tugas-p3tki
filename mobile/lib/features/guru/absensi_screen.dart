import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/api_client.dart';
import '../../models/kelas_guru.dart';
import '../../models/penugasan.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import '../../widgets/penugasan_field.dart';

/// Daftar status absensi yang bisa dipilih per murid.
const List<String> _statusList = ['hadir', 'izin', 'sakit', 'alpa'];

/// Halaman "Absensi" guru — dua tab:
/// 1. Isi Manual: pilih kelas & tanggal, isi status kehadiran tiap murid di
///    kelas itu, simpan sekaligus (bulk upsert satu tanggal lewat POST
///    /guru/absensi).
/// 2. Riwayat: tabel semua catatan absensi bulan berjalan — termasuk yang
///    tercatat OTOMATIS lewat aktivitas murid (unduh materi, menonton video
///    sampai selesai, berkomentar di diskusi — lihat AbsensiOtomatisService
///    di backend) — dengan pencarian nama/NIS & tombol export Excel.
class GuruAbsensiScreen extends StatelessWidget {
  const GuruAbsensiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: GuruAppBar(
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(46),
            child: ColoredBox(
              color: Colors.white,
              child: TabBar(
                labelColor: Color(0xFF731B24),
                unselectedLabelColor: Colors.grey,
                indicatorColor: Color(0xFF731B24),
                tabs: [
                  Tab(text: 'Isi Manual'),
                  Tab(text: 'Riwayat'),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          children: [_IsiManualTab(), _RiwayatTab()],
        ),
        bottomNavigationBar: const GuruBottomNav(currentIndex: GuruBottomNav.tanpaTab),
      ),
    );
  }
}

class _IsiManualTab extends StatefulWidget {
  const _IsiManualTab();

  @override
  State<_IsiManualTab> createState() => _IsiManualTabState();
}

class _IsiManualTabState extends State<_IsiManualTab> {
  DateTime _tanggal = DateTime.now();
  Penugasan? _penugasan;
  Map<int, List<MuridRingkas>> _rosterByKelas = {};
  List<MuridRingkas> _murid = [];
  final Map<int, String?> _statusMurid = {};
  bool _loading = true;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadRoster();
  }

  String get _tanggalIso => DateFormat('yyyy-MM-dd').format(_tanggal);

  /// Roster murid per kelas diambil dari /guru/kelas (dipisah dari pemilihan
  /// Mapel & Kelas lewat [PenugasanField], karena Penugasan tidak membawa
  /// daftar murid — cuma id mapel & kelas).
  Future<void> _loadRoster() async {
    try {
      final res = await ApiClient.instance.dio.get('/guru/kelas');
      final list = (res.data['data'] as List).map((e) => KelasGuru.fromJson(e)).toList();
      setState(() => _rosterByKelas = {for (final k in list) k.id: k.murid});
    } catch (_) {
      // Kalau gagal, roster tetap kosong — _onPenugasanChanged akan menampilkan 0 murid.
    }
  }

  void _onPenugasanChanged(Penugasan? p) {
    setState(() => _penugasan = p);
    _loadAbsensiKelasTerpilih();
  }

  Future<void> _loadAbsensiKelasTerpilih() async {
    if (_penugasan == null) {
      setState(() {
        _murid = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final roster = _rosterByKelas[_penugasan!.kelasId] ?? [];

      final absensiRes = await ApiClient.instance.dio.get('/guru/absensi', queryParameters: {
        'mapel_id': _penugasan!.mapelId,
        'tanggal': _tanggalIso,
      });
      final absensiList = absensiRes.data['data'] as List;

      final statusMap = <int, String?>{for (final m in roster) m.userId: null};
      for (final a in absensiList) {
        final muridId = a['murid_id'];
        if (muridId != null && statusMap.containsKey(muridId)) statusMap[muridId] = a['status'];
      }

      setState(() {
        _murid = roster;
        _statusMurid
          ..clear()
          ..addAll(statusMap);
        _loading = false;
        _error = null;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat data absensi.';
        _loading = false;
      });
    }
  }

  Future<void> _pilihTanggal() async {
    final baru = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (baru == null) return;
    setState(() => _tanggal = baru);
    _loadAbsensiKelasTerpilih();
  }

  Future<void> _simpan() async {
    if (_penugasan == null) return;
    setState(() => _saving = true);
    try {
      final data = _murid
          .where((m) => _statusMurid[m.userId] != null)
          .map((m) => {'murid_id': m.userId, 'status': _statusMurid[m.userId]})
          .toList();
      await ApiClient.instance.dio.post('/guru/absensi', data: {
        'mapel_id': _penugasan!.mapelId,
        'tanggal': _tanggalIso,
        'data': data,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Absensi berhasil disimpan.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan absensi.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _labelStatus(String s) {
    switch (s) {
      case 'hadir':
        return 'Hadir';
      case 'izin':
        return 'Izin';
      case 'sakit':
        return 'Sakit';
      case 'alpa':
        return 'Alpa';
      default:
        return s;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: PageHeading('Absensi'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          child: PenugasanField(onChanged: _onPenugasanChanged),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pilihTanggal,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Tanggal', border: OutlineInputBorder(), isDense: true),
                    child: Text(DateFormat('dd/MM/yyyy').format(_tanggal)),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text(_error!, style: const TextStyle(color: Colors.grey)))
                  : _murid.isEmpty
                      ? const Center(
                          child: Text('Belum ada murid di kelas ini.', style: TextStyle(color: Colors.grey)),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _murid.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final m = _murid[i];
                            return Card(
                              child: ListTile(
                                title: Text(m.nama),
                                subtitle: m.nis != null ? Text('NIS: ${m.nis}') : null,
                                trailing: DropdownButton<String>(
                                  value: _statusMurid[m.userId],
                                  hint: const Text('Pilih'),
                                  items: _statusList
                                      .map((s) => DropdownMenuItem(value: s, child: Text(_labelStatus(s))))
                                      .toList(),
                                  onChanged: (v) => setState(() => _statusMurid[m.userId] = v),
                                ),
                              ),
                            );
                          },
                        ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_loading || _saving || _murid.isEmpty) ? null : _simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF731B24),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Simpan Absensi', style: TextStyle(color: Colors.white)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RiwayatRow {
  _RiwayatRow({required this.tanggal, required this.nama, this.nis, required this.status, this.keterangan});
  final String tanggal;
  final String nama;
  final String? nis;
  final String status;
  final String? keterangan;

  factory _RiwayatRow.fromJson(Map<String, dynamic> json) => _RiwayatRow(
        tanggal: json['tanggal'] ?? '-',
        nama: json['murid']?['nama'] ?? '-',
        nis: json['murid']?['nis'],
        status: json['status'] ?? '-',
        keterangan: json['keterangan'],
      );
}

class _RiwayatTab extends StatefulWidget {
  const _RiwayatTab();

  @override
  State<_RiwayatTab> createState() => _RiwayatTabState();
}

class _RiwayatTabState extends State<_RiwayatTab> {
  DateTime _bulan = DateTime.now();
  final _searchCtrl = TextEditingController();
  String _search = '';
  List<_RiwayatRow> _rows = [];
  List<Penugasan> _penugasanList = [];
  int? _mapelId;
  bool _loading = true;
  bool _mengekspor = false;
  String? _error;

  String get _bulanIso => DateFormat('yyyy-MM').format(_bulan);

  @override
  void initState() {
    super.initState();
    _loadMapelLaluData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Daftar mapel unik yang diampu guru (dari penugasan) untuk dropdown
  /// filter — guru dengan banyak mapel harus pilih salah satu dulu.
  Future<void> _loadMapelLaluData() async {
    try {
      final res = await ApiClient.instance.dio.get('/guru/penugasan');
      final list = (res.data['data'] as List).map((e) => Penugasan.fromJson(e)).toList();
      final unik = <int, Penugasan>{for (final p in list) p.mapelId: p};
      setState(() {
        _penugasanList = unik.values.toList();
        _mapelId ??= _penugasanList.isNotEmpty ? _penugasanList.first.mapelId : null;
      });
    } catch (_) {
      // Guru single-mapel tetap jalan lewat fallback backend meski ini gagal.
    }
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/guru/absensi/riwayat', queryParameters: {
        if (_mapelId != null) 'mapel_id': _mapelId,
        'bulan': _bulanIso,
        if (_search.trim().isNotEmpty) 'search': _search.trim(),
      });
      final list = (res.data['data'] as List).map((e) => _RiwayatRow.fromJson(e)).toList();
      setState(() {
        _rows = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat riwayat absensi.';
        _loading = false;
      });
    }
  }

  Future<void> _pilihBulan() async {
    final baru = await showDatePicker(
      context: context,
      initialDate: _bulan,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Pilih bulan (tanggal diabaikan)',
    );
    if (baru == null) return;
    setState(() => _bulan = baru);
    _load();
  }

  Future<void> _ekspor() async {
    setState(() => _mengekspor = true);
    try {
      final res = await ApiClient.instance.dio.get(
        '/guru/export/absensi',
        queryParameters: {
          if (_mapelId != null) 'mapel_id': _mapelId,
          'format': 'xlsx',
          'bulan': _bulanIso,
        },
        options: Options(responseType: ResponseType.bytes),
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/absensi-$_bulanIso.xlsx');
      await file.writeAsBytes(res.data as List<int>);
      await OpenFilex.open(file.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengekspor absensi.')));
      }
    } finally {
      if (mounted) setState(() => _mengekspor = false);
    }
  }

  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  String _formatBulan(DateTime d) => '${_namaBulan[d.month - 1]} ${d.year}';

  Color _warnaStatus(String status) {
    switch (status) {
      case 'hadir':
        return const Color(0xFF731B24);
      case 'izin':
        return Colors.orange;
      case 'sakit':
        return Colors.blue;
      case 'alpa':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_penugasanList.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: DropdownButtonFormField<int>(
              value: _mapelId,
              decoration: const InputDecoration(labelText: 'Mata Pelajaran', border: OutlineInputBorder(), isDense: true),
              items: _penugasanList.map((p) => DropdownMenuItem(value: p.mapelId, child: Text(p.namaMapel))).toList(),
              onChanged: (v) {
                setState(() => _mapelId = v);
                _load();
              },
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, _penugasanList.length > 1 ? 12 : 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pilihBulan,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Bulan', border: OutlineInputBorder(), isDense: true),
                    child: Text(_formatBulan(_bulan)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _mengekspor ? null : _ekspor,
                icon: _mengekspor
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.file_download_outlined, size: 18),
                label: const Text('Export'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) {
              _search = v;
              _load();
            },
            decoration: InputDecoration(
              hintText: 'Cari nama atau NIS...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(child: Text(_error!, style: const TextStyle(color: Colors.grey)))
                  : _rows.isEmpty
                      ? const Center(child: Text('Belum ada data absensi bulan ini.', style: TextStyle(color: Colors.grey)))
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Tanggal')),
                              DataColumn(label: Text('Nama')),
                              DataColumn(label: Text('NIS')),
                              DataColumn(label: Text('Status')),
                              DataColumn(label: Text('Keterangan')),
                            ],
                            rows: _rows
                                .map((r) => DataRow(cells: [
                                      DataCell(Text(r.tanggal)),
                                      DataCell(Text(r.nama)),
                                      DataCell(Text(r.nis ?? '-')),
                                      DataCell(Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: _warnaStatus(r.status).withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          r.status,
                                          style: TextStyle(color: _warnaStatus(r.status), fontSize: 12, fontWeight: FontWeight.w600),
                                        ),
                                      )),
                                      DataCell(Text(r.keterangan ?? '-', overflow: TextOverflow.ellipsis)),
                                    ]))
                                .toList(),
                          ),
                        ),
        ),
      ],
    );
  }
}
