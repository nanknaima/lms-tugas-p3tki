import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/penugasan.dart';
import 'kelas_lainnya_dialog.dart' show showTambahKelasDialog;

/// Dropdown "Mapel & Kelas" dipakai di semua form guru (Materi, Tugas, Kuis,
/// Pertemuan Online) — pengganti pasangan lama (Kelas dropdown + implisit
/// satu mapel). Guru sekarang bisa mengampu BANYAK (mapel, kelas) sekaligus
/// (lihat backend PenugasanController), jadi harus pilih eksplisit yang mana
/// dipakai untuk konten yang sedang dibuat. Tombol "Ambil Penugasan Baru"
/// membuka [showAmbilPenugasanDialog] untuk klaim kombinasi baru bila yang
/// dibutuhkan belum ada di daftar.
class PenugasanField extends StatefulWidget {
  const PenugasanField({super.key, required this.onChanged});

  final ValueChanged<Penugasan?> onChanged;

  @override
  State<PenugasanField> createState() => _PenugasanFieldState();
}

/// Sentinel value dropdown untuk item "Ambil Penugasan Baru" — dipilih dari
/// dalam dropdown itu sendiri (bukan cuma tombol terpisah di bawahnya) supaya
/// terasa seperti pola "Kelas Lainnya" yang lama, dan tidak terlihat seolah
/// dropdown ini tidak punya cara menambah pilihan.
const _tambahBaruValue = -1;

class _PenugasanFieldState extends State<PenugasanField> {
  List<Penugasan> _daftar = [];
  Penugasan? _terpilih;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int? pilihId}) async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/guru/penugasan');
      final list = (res.data['data'] as List).map((e) => Penugasan.fromJson(e)).toList();
      setState(() {
        _daftar = list;
        _terpilih = pilihId != null
            ? list.where((p) => p.id == pilihId).firstOrNull()
            : (list.isNotEmpty ? list.first : null);
        _loading = false;
      });
      widget.onChanged(_terpilih);
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _ambilBaru() async {
    final baru = await showAmbilPenugasanDialog(context);
    if (baru == null) return;
    await _load(pilihId: baru.id);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _loading
            ? const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()))
            : _daftar.isEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10)),
                        child: const Text(
                          'Anda belum mengambil mata pelajaran & kelas manapun.',
                          style: TextStyle(fontSize: 12, color: Colors.deepOrange),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _ambilBaru,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Ambil Penugasan Baru'),
                      ),
                    ],
                  )
                : DropdownButtonFormField<int>(
                    value: _terpilih?.id,
                    decoration: const InputDecoration(labelText: 'Mapel & Kelas', border: OutlineInputBorder()),
                    items: [
                      ..._daftar.map((p) => DropdownMenuItem(value: p.id, child: Text(p.label))),
                      const DropdownMenuItem(
                        value: _tambahBaruValue,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_circle_outline, size: 16, color: Color(0xFF0D9488)),
                            SizedBox(width: 6),
                            Text(
                              'Ambil Penugasan Baru...',
                              style: TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (v) {
                      if (v == _tambahBaruValue) {
                        _ambilBaru();
                        return;
                      }
                      setState(() => _terpilih = _daftar.where((p) => p.id == v).firstOrNull());
                      widget.onChanged(_terpilih);
                    },
                  ),
      ],
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? firstOrNull() {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}

/// Dialog klaim penugasan baru (mapel+kelas) — daftar kombinasi yang belum
/// diambil guru manapun (first-come-first-served, lihat backend), plus opsi
/// membuat kelas baru kalau yang dibutuhkan belum ada.
Future<Penugasan?> showAmbilPenugasanDialog(BuildContext context) {
  return showModalBottomSheet<Penugasan>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => const _AmbilPenugasanSheet(),
  );
}

class _AmbilPenugasanSheet extends StatefulWidget {
  const _AmbilPenugasanSheet();

  @override
  State<_AmbilPenugasanSheet> createState() => _AmbilPenugasanSheetState();
}

class _AmbilPenugasanSheetState extends State<_AmbilPenugasanSheet> {
  List<PenugasanTersedia> _tersedia = [];
  bool _loading = true;
  bool _mengklaim = false;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/guru/penugasan/tersedia');
      final list = (res.data['data'] as List).map((e) => PenugasanTersedia.fromJson(e)).toList();
      setState(() {
        _tersedia = list;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _klaim(PenugasanTersedia t) async {
    setState(() => _mengklaim = true);
    try {
      final res = await ApiClient.instance.dio.post('/guru/penugasan', data: {
        'mapel_id': t.mapelId,
        'kelas_id': t.kelasId,
      });
      if (mounted) Navigator.of(context).pop(Penugasan.fromJson(res.data['data']));
    } catch (e) {
      setState(() => _mengklaim = false);
      if (mounted) {
        final pesan = (e is DioException && e.response?.statusCode == 409)
            ? 'Kombinasi ini baru saja diambil guru lain. Coba pilih yang lain.'
            : 'Gagal mengambil penugasan.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
        _load();
      }
    }
  }

  Future<void> _buatKelasBaru() async {
    final kelasBaru = await showTambahKelasDialog(context);
    if (kelasBaru != null) _load();
  }

  List<PenugasanTersedia> get _hasilFilter {
    if (_query.trim().isEmpty) return _tersedia;
    final q = _query.toLowerCase();
    return _tersedia.where((t) => t.label.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ambil Penugasan Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            const Text(
              'Pilih mata pelajaran & kelas yang belum diambil guru lain. Klaim bersifat eksklusif — begitu diambil, tidak bisa diambil guru lain lagi.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari mapel atau kelas...',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _hasilFilter.isEmpty
                      ? Center(
                          child: Text(
                            _tersedia.isEmpty
                                ? 'Semua kombinasi mapel & kelas sudah diambil guru lain.'
                                : 'Tidak ada hasil untuk "$_query".',
                            style: const TextStyle(color: Colors.grey),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.separated(
                          itemCount: _hasilFilter.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final t = _hasilFilter[i];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(t.namaMapel, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text('${t.namaKelas} · Paket ${t.paket}'),
                              trailing: _mengklaim
                                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Icon(Icons.chevron_right),
                              onTap: _mengklaim ? null : () => _klaim(t),
                            );
                          },
                        ),
            ),
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _buatKelasBaru,
                icon: const Icon(Icons.add_business_outlined, size: 18),
                label: const Text('Kelas yang saya butuhkan belum ada'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
