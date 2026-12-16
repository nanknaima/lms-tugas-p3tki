import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/nilai_akhir.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Halaman "Nilai Akhir" murid — daftar nilai akhir per mapel yang sudah
/// dirilis guru, dari GET /murid/nilai-akhir.
class NilaiAkhirScreen extends StatefulWidget {
  const NilaiAkhirScreen({super.key});

  @override
  State<NilaiAkhirScreen> createState() => _NilaiAkhirScreenState();
}

class _NilaiAkhirScreenState extends State<NilaiAkhirScreen> {
  List<NilaiAkhirMurid> _items = [];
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
      final res = await ApiClient.instance.dio.get('/murid/nilai-akhir');
      final list = (res.data['data'] as List).map((e) => NilaiAkhirMurid.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat nilai akhir.';
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memuat nilai akhir.')),
        );
      }
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'lulus':
        return Colors.green;
      case 'tidak_lulus':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _labelStatus(String status) {
    switch (status) {
      case 'lulus':
        return 'Lulus';
      case 'tidak_lulus':
        return 'Tidak Lulus';
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MuridAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PageHeading('Nilai Akhir'),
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
                            Center(
                              child: Text('Belum ada nilai akhir yang dirilis.', style: TextStyle(color: Colors.grey)),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final item = _items[i];
                            final warna = _warnaStatus(item.statusKelulusan);
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.mapelNama ?? '-',
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                          ),
                                        ),
                                        Chip(
                                          label: Text(
                                            _labelStatus(item.statusKelulusan),
                                            style: const TextStyle(color: Colors.white, fontSize: 11),
                                          ),
                                          backgroundColor: warna,
                                          padding: EdgeInsets.zero,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.nilaiAkhir.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF731B24),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 14,
                                      runSpacing: 4,
                                      children: [
                                        _Komponen(label: 'Tugas', nilai: item.nilaiTugas),
                                        _Komponen(label: 'Kuis', nilai: item.nilaiKuis),
                                        _Komponen(label: 'Absensi', nilai: item.nilaiAbsensi),
                                        _Komponen(label: 'Ujian', nilai: item.nilaiUjian),
                                      ],
                                    ),
                                    if (item.catatanGuru != null && item.catatanGuru!.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'Catatan guru: ${item.catatanGuru}',
                                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                                        ),
                                      ),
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
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}

/// Label kecil satu komponen nilai (mis. "Tugas: 85").
class _Komponen extends StatelessWidget {
  const _Komponen({required this.label, required this.nilai});

  final String label;
  final num nilai;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: ${nilai.toStringAsFixed(0)}',
      style: const TextStyle(fontSize: 12, color: Colors.grey),
    );
  }
}
