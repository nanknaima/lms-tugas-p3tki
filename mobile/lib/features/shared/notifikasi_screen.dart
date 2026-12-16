import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';
import '../auth/auth_controller.dart';

class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  List<dynamic> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiClient.instance.dio.get('/notifikasi');
      if (!mounted) return;
      setState(() {
        _items = res.data['data']['data'] ?? [];
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _tandaiDibaca(dynamic n) async {
    if (n['is_read'] == true) return;
    try {
      await ApiClient.instance.dio.post('/notifikasi/${n['id']}/read');
      _load();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    // Layar ini dipakai bersama guru & murid, jadi header dan bottom nav
    // mengikuti peran pengguna yang sedang login.
    final isGuru = context.watch<AuthController>().user?.isGuru ?? false;

    return Scaffold(
      appBar: isGuru ? const GuruAppBar() : const MuridAppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PageHeading('Notifikasi'),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const _EmptyNotifikasi()
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (context, i) {
                          final n = _items[i];
                          return ListTile(
                            leading: Icon(
                              n['is_read'] == true ? Icons.notifications_none : Icons.notifications_active,
                              color: n['is_read'] == true ? Colors.grey : const Color(0xFF731B24),
                            ),
                            title: Text(n['judul'] ?? ''),
                            subtitle: Text(n['pesan'] ?? ''),
                            onTap: () => _tandaiDibaca(n),
                          );
                        },
                      ),
                    ),
          ),
        ],
      ),
      bottomNavigationBar: isGuru ? const GuruBottomNav(currentIndex: 1) : const AppBottomNav(currentIndex: 1),
    );
  }
}

/// Tampilan kosong yang menarik saat belum ada aktivitas notifikasi sama
/// sekali — dibuat dari bentuk/ikon Flutter murni (bukan file gambar aset,
/// karena folder assets/images/ pada proyek ini memang belum berisi ilustrasi).
class _EmptyNotifikasi extends StatelessWidget {
  const _EmptyNotifikasi();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 160,
                    height: 160,
                    decoration: const BoxDecoration(color: Color(0xFFF1DFE1), shape: BoxShape.circle),
                  ),
                  Container(
                    width: 116,
                    height: 116,
                    decoration: BoxDecoration(color: const Color(0xFFE8C9CD).withValues(alpha: 0.7), shape: BoxShape.circle),
                  ),
                  Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF731B24), Color(0xFF5F151D)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 42),
                  ),
                  const Positioned(
                    top: 22,
                    right: 18,
                    child: Icon(Icons.auto_awesome, color: Color(0xFF731B24), size: 18),
                  ),
                  const Positioned(
                    bottom: 26,
                    left: 14,
                    child: Icon(Icons.circle, color: Color(0xFF731B24), size: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Belum Ada Notifikasi',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 8),
            const Text(
              'Semua kabar terbaru seputar tugas, kuis, pengumuman, dan jadwal kelas akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
