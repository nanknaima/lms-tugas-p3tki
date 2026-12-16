import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/kelas_guru.dart';
import '../../models/nilai_akhir_guru.dart';
import '../../models/penugasan.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;

/// Halaman "Nilai Akhir" guru — hitung & kelola nilai akhir tiap murid di
/// kelas yang diampu (komponen tugas/kuis/absensi/ujian, catatan,
/// rekomendasi lulus, lalu kirim ke admin untuk diverifikasi).
class GuruNilaiAkhirScreen extends StatefulWidget {
  const GuruNilaiAkhirScreen({super.key});

  @override
  State<GuruNilaiAkhirScreen> createState() => _GuruNilaiAkhirScreenState();
}

class _GuruNilaiAkhirScreenState extends State<GuruNilaiAkhirScreen> {
  List<MuridRingkas> _murid = [];
  Map<int, NilaiAkhirGuru> _nilaiByMurid = {};
  List<Penugasan> _penugasanUnikMapel = [];
  int? _mapelId;
  bool _loading = true;
  String? _error;
  final _cariCtrl = TextEditingController();
  String _cari = '';
  bool _mengirimMassal = false;

  @override
  void initState() {
    super.initState();
    _loadPenugasan();
  }

  @override
  void dispose() {
    _cariCtrl.dispose();
    super.dispose();
  }

  /// Sama dengan jumlahEligible di web: sudah ada rekomendasi, belum dikirim, belum diverifikasi admin.
  int get _jumlahEligible => _nilaiByMurid.values
      .where((n) => n.rekomendasiGuruLulus != null && !n.dikirimKeAdmin && !n.verifiedByAdmin)
      .length;

  Future<void> _kirimSemuaKeAdmin() async {
    final jumlah = _jumlahEligible;
    if (_mengirimMassal || jumlah == 0) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kirim ke Admin'),
        content: Text('Kirim $jumlah murid ke admin untuk validasi kelulusan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kirim')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _mengirimMassal = true);
    try {
      final res = await ApiClient.instance.dio.post(
        '/guru/nilai-akhir/kirim-admin-massal',
        queryParameters: {if (_mapelId != null) 'mapel_id': _mapelId},
      );
      var pesan = (res.data['message'] ?? 'Selesai.').toString();
      final dilewati = res.data['dilewati'];
      if (dilewati is List && dilewati.isNotEmpty) {
        pesan += '\n\nDilewati:\n${dilewati.map((d) => '- ${d['nama']}: ${d['alasan']}').join('\n')}';
      }
      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Kirim ke Admin'),
            content: SingleChildScrollView(child: Text(pesan)),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
          ),
        );
      }
      _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengirim ke admin.')));
      }
    } finally {
      if (mounted) setState(() => _mengirimMassal = false);
    }
  }

  Future<void> _loadPenugasan() async {
    try {
      final res = await ApiClient.instance.dio.get('/guru/penugasan');
      final list = (res.data['data'] as List).map((e) => Penugasan.fromJson(e)).toList();
      final unik = <int, Penugasan>{for (final p in list) p.mapelId: p};
      setState(() {
        _penugasanUnikMapel = unik.values.toList();
        _mapelId ??= _penugasanUnikMapel.isNotEmpty ? _penugasanUnikMapel.first.mapelId : null;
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
      final results = await Future.wait([
        ApiClient.instance.dio.get('/guru/kelas'),
        ApiClient.instance.dio.get('/guru/nilai-akhir', queryParameters: {if (_mapelId != null) 'mapel_id': _mapelId}),
      ]);
      final kelasList = (results[0].data['data'] as List).map((e) => KelasGuru.fromJson(e)).toList();
      final Map<int, MuridRingkas> muridMap = {};
      for (final k in kelasList) {
        for (final m in k.murid) {
          muridMap[m.userId] = m;
        }
      }
      final nilaiList = (results[1].data['data']['data'] as List).map((e) => NilaiAkhirGuru.fromJson(e)).toList();
      final Map<int, NilaiAkhirGuru> nilaiMap = {for (final n in nilaiList) n.muridId: n};

      setState(() {
        _murid = muridMap.values.toList();
        _nilaiByMurid = nilaiMap;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat nilai akhir.';
        _loading = false;
      });
    }
  }

  Future<void> _hitung(int muridId) async {
    try {
      await ApiClient.instance.dio.post(
        '/guru/nilai-akhir/$muridId/hitung',
        queryParameters: {if (_mapelId != null) 'mapel_id': _mapelId},
      );
      _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghitung nilai.')));
      }
    }
  }

  List<MuridRingkas> get _muridTampil => _cari.isEmpty
      ? _murid
      : _murid.where((m) => m.nama.toLowerCase().contains(_cari) || (m.nis ?? '').toLowerCase().contains(_cari)).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: PageHeading('Nilai Akhir')),
          if (_penugasanUnikMapel.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: DropdownButtonFormField<int>(
                value: _mapelId,
                decoration: const InputDecoration(labelText: 'Mata Pelajaran', border: OutlineInputBorder(), isDense: true),
                items: _penugasanUnikMapel.map((p) => DropdownMenuItem(value: p.mapelId, child: Text(p.namaMapel))).toList(),
                onChanged: (v) {
                  setState(() => _mapelId = v);
                  _load();
                },
              ),
            ),
          if (!_loading && _murid.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cariCtrl,
                      onChanged: (v) => setState(() => _cari = v.trim().toLowerCase()),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'Cari nama atau NIS murid...',
                        prefixIcon: Icon(Icons.search, size: 20),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: (_jumlahEligible == 0 || _mengirimMassal) ? null : _kirimSemuaKeAdmin,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                    child: Text(
                      _mengirimMassal ? 'Mengirim...' : 'Kirim Semua ($_jumlahEligible)',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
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
                        : _murid.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(child: Text('Belum ada murid di kelas Anda.', style: TextStyle(color: Colors.grey))),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(12),
                                itemCount: _muridTampil.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final m = _muridTampil[i];
                                  final nilai = _nilaiByMurid[m.userId];
                                  return nilai == null
                                      ? Card(
                                          child: ListTile(
                                            title: Text(m.nama),
                                            subtitle: m.nis != null ? Text('NIS: ${m.nis}') : null,
                                            trailing: ElevatedButton(
                                              onPressed: () => _hitung(m.userId),
                                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                                              child: const Text('Hitung Nilai', style: TextStyle(color: Colors.white)),
                                            ),
                                          ),
                                        )
                                      : _NilaiAkhirCard(murid: m, nilai: nilai, mapelId: _mapelId, onRefresh: _load);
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

/// Kartu nilai akhir seorang murid: komponen (read-only), catatan guru,
/// toggle rekomendasi lulus, tombol Simpan/Hitung Ulang/Kirim ke Admin.
class _NilaiAkhirCard extends StatefulWidget {
  const _NilaiAkhirCard({required this.murid, required this.nilai, this.mapelId, required this.onRefresh});

  final MuridRingkas murid;
  final NilaiAkhirGuru nilai;
  final int? mapelId;
  final VoidCallback onRefresh;

  @override
  State<_NilaiAkhirCard> createState() => _NilaiAkhirCardState();
}

class _NilaiAkhirCardState extends State<_NilaiAkhirCard> {
  late final TextEditingController _catatanCtrl;
  bool? _rekomendasiLulus;
  bool _saving = false;
  bool _hitungUlang = false;
  bool _mengirim = false;

  @override
  void initState() {
    super.initState();
    _catatanCtrl = TextEditingController(text: widget.nilai.catatanGuru ?? '');
    _rekomendasiLulus = widget.nilai.rekomendasiGuruLulus;
  }

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _saving = true);
    try {
      await ApiClient.instance.dio.put('/guru/nilai-akhir/${widget.nilai.id}', data: {
        'catatan_guru': _catatanCtrl.text.trim(),
        'rekomendasi_guru_lulus': _rekomendasiLulus ?? false,
      });
      widget.onRefresh();
    } catch (_) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan nilai.')));
      }
    }
  }

  Future<void> _hitungUlangNilai() async {
    setState(() => _hitungUlang = true);
    try {
      await ApiClient.instance.dio.post(
        '/guru/nilai-akhir/${widget.murid.userId}/hitung',
        queryParameters: {if (widget.mapelId != null) 'mapel_id': widget.mapelId},
      );
      widget.onRefresh();
    } catch (_) {
      setState(() => _hitungUlang = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghitung ulang nilai.')));
      }
    }
  }

  Future<void> _kirimAdmin() async {
    setState(() => _mengirim = true);
    try {
      await ApiClient.instance.dio.post('/guru/nilai-akhir/${widget.nilai.id}/kirim-admin');
      widget.onRefresh();
    } catch (_) {
      setState(() => _mengirim = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengirim ke admin.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.nilai;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${widget.murid.nama}${widget.murid.nis != null ? ' (${widget.murid.nis})' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  n.nilaiAkhir.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF731B24)),
                ),
              ],
            ),
            if (n.dirilisKeMurid || n.verifiedByAdmin) ...[
              const SizedBox(height: 4),
              Text(
                [
                  if (n.verifiedByAdmin) 'Terverifikasi admin',
                  if (n.dirilisKeMurid) 'Sudah dirilis ke murid',
                ].join(' · '),
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text('Tugas: ${n.nilaiTugas.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Kuis: ${n.nilaiKuis.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Absensi: ${n.nilaiAbsensi.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Ujian: ${n.nilaiUjian.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _catatanCtrl,
              decoration: const InputDecoration(labelText: 'Catatan Guru', border: OutlineInputBorder(), isDense: true),
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('Rekomendasi:', style: TextStyle(fontSize: 13)),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Lulus'),
                  selected: _rekomendasiLulus == true,
                  onSelected: (_) => setState(() => _rekomendasiLulus = true),
                  selectedColor: const Color(0xFFF1DFE1),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Tidak Lulus'),
                  selected: _rekomendasiLulus == false,
                  onSelected: (_) => setState(() => _rekomendasiLulus = false),
                  selectedColor: Colors.red.shade100,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: _hitungUlang ? null : _hitungUlangNilai,
                  child: _hitungUlang
                      ? const SizedBox(height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Hitung Ulang'),
                ),
                ElevatedButton(
                  onPressed: _saving ? null : _simpan,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
                  child: _saving
                      ? const SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Simpan', style: TextStyle(color: Colors.white)),
                ),
                ElevatedButton(
                  onPressed: (_rekomendasiLulus == null || _mengirim) ? null : _kirimAdmin,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: _mengirim
                      ? const SizedBox(
                          height: 14,
                          width: 14,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Kirim ke Admin', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
