import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../models/penugasan.dart';
import '../../models/pertemuan_online.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/join_meeting_button.dart';
import '../../widgets/penugasan_field.dart';
import '../shared/pengumuman_slideshow.dart';

/// Dashboard guru — diselaraskan dengan bahasa visual dashboard murid: AppBar
/// teal bersama ([GuruAppBar], avatar -> dropdown Kelola Profil/Media
/// Library/Pengaturan/Bantuan/Keluar) + grid menu ikon flat di body. Guru
/// belum punya bottom nav (belum diminta) — tile "Profil" di grid jadi jalan
/// masuk ke GuruProfilScreen selain lewat dropdown avatar. Kartu "Mata
/// Pelajaran yang Diampu" menampilkan SEMUA penugasan guru (bisa lebih dari
/// satu mapel & kelas — lihat backend PenugasanController), bukan cuma satu
/// seperti model lama, plus tombol untuk mengambil penugasan baru.
class GuruDashboardScreen extends StatefulWidget {
  const GuruDashboardScreen({super.key});

  @override
  State<GuruDashboardScreen> createState() => _GuruDashboardScreenState();
}

class _GuruDashboardScreenState extends State<GuruDashboardScreen> {
  List<PertemuanOnline> _pertemuan = [];
  List<Penugasan> _penugasan = [];
  bool _loadingPenugasan = true;

  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _refreshPertemuan();
    // Status tombol Join dihitung backend dari jam sekarang — ambil ulang tiap 30 detik (sama seperti web).
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _refreshPertemuan());
    _loadPenugasan();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _refreshPertemuan() async {
    try {
      final res = await ApiClient.instance.dio.get('/pertemuan-online/upcoming');
      if (!mounted) return;
      setState(() => _pertemuan = (res.data['data'] as List).map((e) => PertemuanOnline.fromJson(e)).toList());
    } catch (_) {}
  }

  Future<void> _loadPenugasan() async {
    setState(() => _loadingPenugasan = true);
    try {
      final res = await ApiClient.instance.dio.get('/guru/penugasan');
      final list = (res.data['data'] as List).map((e) => Penugasan.fromJson(e)).toList();
      setState(() {
        _penugasan = list;
        _loadingPenugasan = false;
      });
    } catch (_) {
      setState(() => _loadingPenugasan = false);
    }
  }

  Future<void> _ambilPenugasanBaru() async {
    final baru = await showAmbilPenugasanDialog(context);
    if (baru != null) _loadPenugasan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBFA),
      appBar: const GuruAppBar(),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PengumumanSlideshowWidget(onTapItem: (item) => context.push('/pengumuman/${item.id}')),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.menu_book_outlined, color: Colors.white),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text('Mata Pelajaran yang Diampu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                            InkWell(
                              onTap: _ambilPenugasanBaru,
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.add_circle_outline, color: Colors.white, size: 16),
                                    SizedBox(width: 4),
                                    Text('Ambil', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_loadingPenugasan)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            ),
                          )
                        else if (_penugasan.isEmpty)
                          const Text(
                            'Anda belum mengambil mata pelajaran & kelas manapun. Ketuk "Ambil" untuk memulai.',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _penugasan
                                .map((p) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        p.label,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Menu Mengajar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                    children: [
                      _MenuTile(icon: Icons.menu_book_outlined, label: 'Materi', onTap: () => context.push('/guru/materi')),
                      _MenuTile(icon: Icons.assignment_outlined, label: 'Tugas', onTap: () => context.push('/guru/tugas')),
                      _MenuTile(icon: Icons.fact_check_outlined, label: 'Absensi', onTap: () => context.push('/guru/absensi')),
                      _MenuTile(
                        icon: Icons.video_call_outlined,
                        label: 'Pertemuan\nOnline',
                        onTap: () => context.push('/guru/pertemuan-online'),
                      ),
                      _MenuTile(icon: Icons.quiz_outlined, label: 'Kuis', onTap: () => context.push('/guru/kuis')),
                      _MenuTile(icon: Icons.grade_outlined, label: 'Nilai Akhir', onTap: () => context.push('/guru/nilai-akhir')),
                      _MenuTile(
                        icon: Icons.chat_bubble_outline,
                        label: 'Chats',
                        onTap: () => context.push('/guru/chats'),
                      ),
                      _MenuTile(
                        icon: Icons.person_outline,
                        label: 'Profil',
                        onTap: () => context.push('/guru/profil'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Pertemuan Online Terdekat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  if (_pertemuan.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text('Belum ada pertemuan online terjadwal.', style: TextStyle(color: Colors.grey.shade600)),
                      ),
                    )
                  else
                    ..._pertemuan.map((p) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3)),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: const Color(0xFFCCFBF1), borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.video_call_outlined, color: Color(0xFF0D9488)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    Text(
                                      '${p.tanggal} · ${p.jamMulai}–${p.jamSelesai}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              JoinMeetingButton(pertemuan: p, isMurid: false),
                            ],
                          ),
                        )),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: 0),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: Color(0xFFCCFBF1), shape: BoxShape.circle),
                child: Icon(icon, color: const Color(0xFF0D9488), size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
