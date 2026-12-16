import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/mapel.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';
import 'tabs/diskusi_tab.dart';
import 'tabs/info_tab.dart';
import 'tabs/kuis_tab.dart';
import 'tabs/materi_tab.dart';
import 'tabs/tugas_tab.dart';

/// Halaman detail mata pelajaran — gaya SIAKAD: AppBar dengan strip statistik
/// kelas (kode/pengajar/peserta/periode) + 5 tab (Info, Diskusi, Materi,
/// Tugas, Kuis).
///
/// [mapel] opsional: dikirim lewat parameter `extra` dari MapelListScreen supaya
/// tampilan awal tidak perlu menunggu fetch. Data itu berasal dari endpoint
/// daftar (/murid/mapel) sehingga [Mapel.jumlahPeserta] & [Mapel.periodeAkademik]
/// masih null — karena itu [_loadMapel] tetap selalu dipanggil di background
/// untuk melengkapi statistik tersebut lewat GET /murid/mapel/{id}.
class MapelDetailScreen extends StatefulWidget {
  const MapelDetailScreen({super.key, required this.mapelId, this.mapel, this.initialTabIndex = 0});

  final int mapelId;
  final Mapel? mapel;
  // 0=Info, 1=Diskusi, 2=Materi, 3=Tugas, 4=Kuis — dipakai ChatsScreen untuk lompat langsung ke tab Diskusi.
  final int initialTabIndex;

  @override
  State<MapelDetailScreen> createState() => _MapelDetailScreenState();
}

class _MapelDetailScreenState extends State<MapelDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Mapel? _mapel;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: widget.initialTabIndex);
    _mapel = widget.mapel;
    _loadMapel();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadMapel() async {
    // Hanya tampilkan spinner layar penuh kalau belum ada data sama sekali
    // (mis. dibuka langsung lewat route tanpa `extra`). Kalau sudah ada
    // widget.mapel, fetch ini jalan diam-diam di background untuk melengkapi
    // jumlahPeserta & periodeAkademik.
    if (_mapel == null) setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/murid/mapel/${widget.mapelId}');
      final mapel = Mapel.fromJson(res.data['data']);
      setState(() {
        _mapel = mapel;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MuridAppBar(
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(176),
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _mapel?.namaMapel ?? 'Mata Pelajaran',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: _StatBaris(label: 'Kode', value: _mapel?.kode ?? '-')),
                          Expanded(
                            child: _StatBaris(
                              label: 'Pengajar',
                              value: _mapel?.guru?.user.nama ?? 'Belum ditentukan',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: _StatBaris(
                              label: 'Peserta',
                              value: _mapel?.jumlahPeserta != null ? '${_mapel!.jumlahPeserta} murid' : '-',
                            ),
                          ),
                          Expanded(
                            child: _StatBaris(label: 'Periode', value: _mapel?.periodeAkademik ?? '-'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  labelColor: const Color(0xFF731B24),
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: const Color(0xFF731B24),
                  tabs: const [
                    Tab(text: 'Info'),
                    Tab(text: 'Diskusi'),
                    Tab(text: 'Materi'),
                    Tab(text: 'Tugas'),
                    Tab(text: 'Kuis'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                InfoTab(mapelId: widget.mapelId, mapel: _mapel),
                DiskusiTab(mapelId: widget.mapelId),
                MateriTab(mapelId: widget.mapelId),
                TugasTab(mapelId: widget.mapelId),
                KuisTab(mapelId: widget.mapelId),
              ],
            ),
      bottomNavigationBar: const AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
    );
  }
}

/// Satu baris kecil statistik kelas (label + nilai) di strip AppBar — dipakai
/// 4x dalam grid 2x2 (Kode/Pengajar/Peserta/Periode).
class _StatBaris extends StatelessWidget {
  const _StatBaris({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }
}
