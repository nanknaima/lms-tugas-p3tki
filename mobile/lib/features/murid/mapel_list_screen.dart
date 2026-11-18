import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../models/mapel.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Daftar mata pelajaran murid — layar tujuan tab "Mapel" di bottom nav.
class MapelListScreen extends StatefulWidget {
  const MapelListScreen({super.key});

  @override
  State<MapelListScreen> createState() => _MapelListScreenState();
}

class _MapelListScreenState extends State<MapelListScreen> {
  List<Mapel> _mapel = [];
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
      final res = await ApiClient.instance.dio.get('/murid/mapel');
      final data = (res.data['data'] as List).map((e) => Mapel.fromJson(e)).toList();
      setState(() {
        _mapel = data;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat daftar mata pelajaran.';
        _loading = false;
      });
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
            child: PageHeading('Mata Pelajaran'),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? ListView(
                          children: [
                            const SizedBox(height: 80),
                            Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
                          ],
                        )
                      : _mapel.isEmpty
                          ? ListView(
                              children: const [
                                SizedBox(height: 80),
                                Center(child: Text('Belum ada mata pelajaran.', style: TextStyle(color: Colors.grey))),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _mapel.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                final m = _mapel[i];
                                return Card(
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: Color(0xFF0D9488),
                                      child: Icon(Icons.menu_book, color: Colors.white),
                                    ),
                                    title: Text(m.namaMapel, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle:
                                        Text(m.guru != null ? 'Pengajar: ${m.guru!.user.nama}' : 'Belum ada pengajar'),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => context.push('/murid/materi/${m.id}', extra: m),
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }
}
