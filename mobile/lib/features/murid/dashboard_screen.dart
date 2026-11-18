import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../models/kuis.dart';
import '../../models/leaderboard.dart';
import '../../models/pertemuan_online.dart';
import '../../models/tugas.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/join_meeting_button.dart';
import '../../widgets/murid_app_bar.dart';
import '../shared/pengumuman_slideshow.dart';

/// Dashboard murid — appbar teal tetap (lihat [MuridAppBar]), lalu kalender
/// "Jadwal Terdekat", daftar tugas/kuis mendatang, grid "Kelasku", kartu
/// gamifikasi, dan pengumuman sekolah paling bawah.
class MuridDashboardScreen extends StatefulWidget {
  const MuridDashboardScreen({super.key});

  @override
  State<MuridDashboardScreen> createState() => _MuridDashboardScreenState();
}

class _MuridDashboardScreenState extends State<MuridDashboardScreen> {
  List<PertemuanOnline> _pertemuan = [];
  List<TugasRingkas> _tugas = [];
  List<Kuis> _kuis = [];
  Leaderboard? _leaderboard;

  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
    // Status tombol Join (Belum Aktif / Join Meeting / Sudah Selesai) dihitung backend
    // dari jam sekarang — ambil ulang tiap 30 detik supaya berubah tanpa refresh manual (sama seperti web).
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _refreshPertemuan());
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

  Future<void> _load() async {
    try {
      final resP = await ApiClient.instance.dio.get('/pertemuan-online/upcoming');
      final resT = await ApiClient.instance.dio.get('/murid/tugas');
      setState(() {
        _pertemuan = (resP.data['data'] as List).map((e) => PertemuanOnline.fromJson(e)).toList();
        _tugas = (resT.data['data'] as List).map((e) => TugasRingkas.fromJson(e)).toList();
      });
    } catch (_) {}
    try {
      final resK = await ApiClient.instance.dio.get('/murid/kuis');
      setState(() => _kuis = (resK.data['data'] as List).map((e) => Kuis.fromJson(e)).toList());
    } catch (_) {}
    try {
      final resL = await ApiClient.instance.dio.get('/murid/leaderboard');
      setState(() => _leaderboard = Leaderboard.fromJson(resL.data['data']));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final tugasMendatang = _tugas.where((t) => t.status == 'belum' || t.status == 'terlambat').take(3).toList();
    // Kuis yang belum berakhir (backend sudah membuang yang lewat) — ikut tampil di daftar yang sama.
    final kuisMendatang = _kuis.where((k) => DateTime.now().isBefore(k.selesaiDate)).take(3).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const MuridAppBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Pengumuman Sekolah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            PengumumanSlideshowWidget(onTapItem: (item) => context.push('/pengumuman/${item.id}')),
            const SizedBox(height: 24),
            _JadwalCalendarCard(pertemuan: _pertemuan),
            const SizedBox(height: 24),
            const Text('Tugas & Kuis Mendatang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            if (tugasMendatang.isEmpty && kuisMendatang.isEmpty)
              _CardShell(
                child: const ListTile(
                  leading: Icon(Icons.celebration_outlined, color: Color(0xFF0D9488)),
                  title: Text('Tidak ada tugas atau kuis mendatang'),
                ),
              ),
            ...kuisMendatang.map((k) {
              final buka = !DateTime.now().isBefore(k.mulaiDate);
              return _CardShell(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCCFBF1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.quiz_outlined, color: Color(0xFF0D9488), size: 20),
                  ),
                  title: Text(k.judul, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text(
                    'Kuis · ${k.totalSoal} soal · berakhir ${k.selesaiDate.toLocal().toString().substring(0, 16)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Chip(
                    label: Text(buka ? 'kuis' : 'belum dibuka', style: const TextStyle(fontSize: 10, color: Colors.white)),
                    backgroundColor: buka ? const Color(0xFF0D9488) : Colors.grey,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  onTap: buka ? () => context.push('/murid/kuis/${k.id}') : () => context.push('/murid/kuis'),
                ),
              );
            }),
            ...tugasMendatang.map((t) => _CardShell(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCFBF1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.assignment_outlined, color: Color(0xFF0D9488), size: 20),
                    ),
                    title: Text(t.judul, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    subtitle: Text('Deadline: ${t.deadline}', style: const TextStyle(fontSize: 12)),
                    trailing: Chip(
                      label: Text(t.status, style: const TextStyle(fontSize: 10, color: Colors.white)),
                      backgroundColor: t.status == 'terlambat' ? Colors.redAccent : const Color(0xFF0D9488),
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    onTap: () => context.push('/murid/tugas/${t.id}'),
                  ),
                )),
            const SizedBox(height: 24),
            const Text('Kelasku', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            const _KelaskuGrid(),
            const SizedBox(height: 24),
            _GamifikasiCard(leaderboard: _leaderboard),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}

/// Kartu "Jadwal Terdekat" dengan kalender bulan yang bisa ditap — tanggal
/// dengan titik teal berarti ada pertemuan online terjadwal (data dari GET
/// /pertemuan-online/upcoming). Jadwal kelas rutin yang diinput guru akan
/// menyusul saat modul Guru dikerjakan; untuk sekarang kalender ini memakai
/// data pertemuan online yang sudah ada sebagai sumbernya.
class _JadwalCalendarCard extends StatefulWidget {
  const _JadwalCalendarCard({required this.pertemuan});

  final List<PertemuanOnline> pertemuan;

  @override
  State<_JadwalCalendarCard> createState() => _JadwalCalendarCardState();
}

class _JadwalCalendarCardState extends State<_JadwalCalendarCard> {
  late DateTime _bulanFokus;
  late DateTime _tanggalDipilih;
  bool _expanded = false;

  static const _namaBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];
  static const _namaHari = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _bulanFokus = DateTime(now.year, now.month);
    _tanggalDipilih = DateTime(now.year, now.month, now.day);
  }

  Map<DateTime, List<PertemuanOnline>> get _eventPerHari {
    final map = <DateTime, List<PertemuanOnline>>{};
    for (final p in widget.pertemuan) {
      final tgl = DateTime.tryParse(p.tanggal)?.toLocal();
      if (tgl == null) continue;
      final key = DateTime(tgl.year, tgl.month, tgl.day);
      map.putIfAbsent(key, () => []).add(p);
    }
    return map;
  }

  bool _samaHari(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final eventPerHari = _eventPerHari;
    final awalBulan = DateTime(_bulanFokus.year, _bulanFokus.month, 1);
    final jumlahHari = DateTime(_bulanFokus.year, _bulanFokus.month + 1, 0).day;
    // weekday: Senin=1..Minggu=7 -> offset sel kosong sebelum tanggal 1.
    final offsetAwal = awalBulan.weekday - 1;
    final eventHariIni = eventPerHari[_tanggalDipilih] ?? [];

    return _CardShell(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jadwal Terdekat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: _expanded ? const Color(0xFF0D9488) : Colors.grey,
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
            firstChild: _kalenderDanJadwal(eventPerHari, offsetAwal, jumlahHari, eventHariIni),
            secondChild: const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _kalenderDanJadwal(
    Map<DateTime, List<PertemuanOnline>> eventPerHari,
    int offsetAwal,
    int jumlahHari,
    List<PertemuanOnline> eventHariIni,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() => _bulanFokus = DateTime(_bulanFokus.year, _bulanFokus.month - 1)),
              ),
              Text(
                '${_namaBulan[_bulanFokus.month - 1]} ${_bulanFokus.year}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right),
                onPressed: () => setState(() => _bulanFokus = DateTime(_bulanFokus.year, _bulanFokus.month + 1)),
              ),
            ],
          ),
          Row(
            children: _namaHari
                .map((h) => Expanded(
                      child: Center(
                        child: Text(h, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: offsetAwal + jumlahHari,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
            itemBuilder: (context, i) {
              if (i < offsetAwal) return const SizedBox.shrink();
              final tanggal = DateTime(_bulanFokus.year, _bulanFokus.month, i - offsetAwal + 1);
              final adaEvent = eventPerHari.containsKey(tanggal);
              final terpilih = _samaHari(tanggal, _tanggalDipilih);
              final hariIni = _samaHari(tanggal, DateTime.now());

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _tanggalDipilih = tanggal),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: terpilih ? const Color(0xFF0D9488) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: hariIni && !terpilih ? Border.all(color: const Color(0xFF0D9488)) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${tanggal.day}',
                        style: TextStyle(
                          fontSize: 12,
                          color: terpilih ? Colors.white : Colors.black87,
                          fontWeight: terpilih || hariIni ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (adaEvent)
                        Container(
                          margin: const EdgeInsets.only(top: 1),
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: terpilih ? Colors.white : const Color(0xFF0D9488),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          const Divider(height: 24),
          if (eventHariIni.isEmpty)
            const Text(
              'Tidak ada jadwal pertemuan online terdekat.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            )
          else
            Column(
              children: eventHariIni
                  .map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.judul,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text('${p.jamMulai}–${p.jamSelesai}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                            ),
                            JoinMeetingButton(pertemuan: p),
                          ],
                        ),
                      ))
                  .toList(),
            ),
      ],
    );
  }
}

/// Grid "Kelasku" — akses cepat ke Tagihan, Mapel, Kuis, Kartu Siswa, Progres
/// Belajar, Nilai Akhir, Absensi, dan Pendaftaran Acara Wisuda. Absensi &
/// Nilai Akhir sengaja dipindah dari halaman Profil ke sini.
class _KelaskuGrid extends StatelessWidget {
  const _KelaskuGrid();

  static const _menu = [
    (icon: Icons.receipt_long_outlined, label: 'Tagihan', path: '/murid/tagihan'),
    (icon: Icons.menu_book_outlined, label: 'Mapel', path: '/murid/materi'),
    (icon: Icons.quiz_outlined, label: 'Kuis', path: '/murid/kuis'),
    (icon: Icons.badge_outlined, label: 'Kartu Siswa', path: '/murid/kartu-siswa'),
    (icon: Icons.trending_up_outlined, label: 'Progres Belajar', path: '/murid/progres-belajar'),
    (icon: Icons.grade_outlined, label: 'Nilai Akhir', path: '/murid/nilai-akhir'),
    (icon: Icons.qr_code_scanner_outlined, label: 'Absensi', path: '/murid/absensi'),
    (icon: Icons.school_outlined, label: 'Wisuda', path: '/murid/wisuda'),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 14,
      crossAxisSpacing: 8,
      childAspectRatio: 0.8,
      children: _menu.map((m) {
        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.push(m.path),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: const Color(0xFFCCFBF1), borderRadius: BorderRadius.circular(14)),
                child: Icon(m.icon, color: const Color(0xFF0D9488)),
              ),
              const SizedBox(height: 6),
              Text(m.label, style: const TextStyle(fontSize: 10.5), textAlign: TextAlign.center),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Kartu Gamifikasi — "Poin Kamu" & "Peringkat Kelas", diambil dari
/// GET /murid/leaderboard (akumulasi skor kuis). Tap untuk buka papan
/// peringkat lengkap kelasnya.
class _GamifikasiCard extends StatelessWidget {
  const _GamifikasiCard({required this.leaderboard});

  final Leaderboard? leaderboard;

  @override
  Widget build(BuildContext context) {
    final lb = leaderboard;
    final poin = lb != null ? '${lb.poinSaya} pts' : '...';
    final peringkat = lb?.peringkatSaya != null ? '#${lb!.peringkatSaya} /${lb.totalMurid}' : '-';

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/murid/leaderboard'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _statPoin(icon: Icons.emoji_events_outlined, label: 'Poin Kamu', value: poin),
            Container(width: 1, height: 36, color: Colors.white24),
            _statPoin(icon: Icons.military_tech_outlined, label: 'Peringkat Kelas', value: peringkat, alignEnd: true),
          ],
        ),
      ),
    );
  }

  Widget _statPoin({required IconData icon, required String label, required String value, bool alignEnd = false}) {
    final content = Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
      ],
    );
    final avatar = Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 20),
    );
    return Expanded(
      child: Row(
        mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: alignEnd
            ? [content, const SizedBox(width: 10), avatar]
            : [avatar, const SizedBox(width: 10), content],
      ),
    );
  }
}

/// Kartu putih rounded dengan shadow tipis — dipakai berulang di dashboard ini.
class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.padding, this.margin});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: padding == null ? ClipRRect(borderRadius: BorderRadius.circular(14), child: child) : child,
    );
  }
}
