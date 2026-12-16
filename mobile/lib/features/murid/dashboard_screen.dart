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

/// Dashboard murid — appbar maroon tetap (lihat [MuridAppBar]), lalu kalender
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

  /// Satu item tenggat (tugas atau kuis) yang sudah diseragamkan supaya bisa
  /// diurutkan berdasarkan waktu terdekat.
  List<_ItemTenggat> _itemTenggat() {
    final now = DateTime.now();
    final items = <_ItemTenggat>[];
    for (final t in _tugas.where((t) => t.status == 'belum' || t.status == 'terlambat')) {
      final batas = DateTime.tryParse(t.deadline)?.toLocal();
      items.add(_ItemTenggat(
        judul: t.judul,
        jenis: 'Tugas',
        icon: Icons.assignment_outlined,
        batas: batas,
        terlambat: t.status == 'terlambat' || (batas != null && batas.isBefore(now)),
        bisaDibuka: true,
        path: '/murid/tugas/${t.id}',
      ));
    }
    for (final k in _kuis.where((k) => now.isBefore(k.selesaiDate))) {
      final buka = !now.isBefore(k.mulaiDate);
      items.add(_ItemTenggat(
        judul: k.judul,
        jenis: 'Kuis · ${k.totalSoal} soal',
        icon: Icons.quiz_outlined,
        batas: k.selesaiDate.toLocal(),
        terlambat: false,
        bisaDibuka: buka,
        path: buka ? '/murid/kuis/${k.id}' : '/murid/kuis',
      ));
    }
    // Yang terlambat paling atas, lalu urut dari tenggat terdekat.
    items.sort((a, b) {
      if (a.terlambat != b.terlambat) return a.terlambat ? -1 : 1;
      return (a.batas ?? DateTime(9999)).compareTo(b.batas ?? DateTime(9999));
    });
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final tenggat = _itemTenggat();
    final fokus = tenggat.isNotEmpty ? tenggat.first : null;
    final sisanya = tenggat.skip(1).take(4).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F7),
      appBar: const MuridAppBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1) Hal terpenting dulu: apa yang harus dikerjakan sekarang.
            _FokusCard(item: fokus, totalTenggat: tenggat.length),
            const SizedBox(height: 24),

            // 2) Daftar tenggat berikutnya, urut dari yang paling dekat.
            if (sisanya.isNotEmpty) ...[
              const _JudulBagian('Tenggat Berikutnya'),
              const SizedBox(height: 8),
              ...sisanya.map((item) => _TenggatTile(item: item)),
              const SizedBox(height: 16),
            ],

            // 3) Menu belajar utama — hanya 4 yang paling sering dipakai.
            const _JudulBagian('Menu Belajar'),
            const SizedBox(height: 12),
            const _KelaskuGrid(),
            const SizedBox(height: 20),

            const _JudulBagian('Jadwal & Pencapaian'),
            const SizedBox(height: 12),
            _JadwalCalendarCard(pertemuan: _pertemuan),
            const SizedBox(height: 12),
            _GamifikasiCard(leaderboard: _leaderboard),
            const SizedBox(height: 24),

            // 4) Menu yang jarang dipakai dikumpulkan di satu baris ringkas.
            const _JudulBagian('Layanan Lainnya'),
            const SizedBox(height: 12),
            const _LayananLainnya(),
            const SizedBox(height: 24),

            const _JudulBagian('Pengumuman Sekolah'),
            const SizedBox(height: 10),
            PengumumanSlideshowWidget(onTapItem: (item) => context.push('/pengumuman/${item.id}')),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}

/// Data ringkas satu tenggat (tugas/kuis) untuk dashboard.
class _ItemTenggat {
  const _ItemTenggat({
    required this.judul,
    required this.jenis,
    required this.icon,
    required this.batas,
    required this.terlambat,
    required this.bisaDibuka,
    required this.path,
  });

  final String judul;
  final String jenis;
  final IconData icon;
  final DateTime? batas;
  final bool terlambat;
  final bool bisaDibuka;
  final String path;

  /// Teks waktu yang mudah dipahami: "Terlambat", "Hari ini 23.59",
  /// "Besok 10.00", "3 hari lagi", atau tanggal bila masih jauh.
  String get sisaWaktu {
    if (terlambat) return 'Terlambat';
    final b = batas;
    if (b == null) return '-';
    final now = DateTime.now();
    final jam = '${b.hour.toString().padLeft(2, '0')}.${b.minute.toString().padLeft(2, '0')}';
    final hariIni = DateTime(now.year, now.month, now.day);
    final hariBatas = DateTime(b.year, b.month, b.day);
    final selisihHari = hariBatas.difference(hariIni).inDays;
    if (selisihHari <= 0) return 'Hari ini $jam';
    if (selisihHari == 1) return 'Besok $jam';
    if (selisihHari < 7) return '$selisihHari hari lagi';
    return '${b.day}/${b.month}/${b.year}';
  }

  /// Mendesak bila terlambat atau tenggatnya hari ini/besok.
  bool get mendesak {
    if (terlambat) return true;
    final b = batas;
    return b != null && b.difference(DateTime.now()).inHours < 48;
  }
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Text(teks, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF1F2937)));
  }
}

/// Kartu besar paling atas: satu hal yang paling perlu dikerjakan sekarang.
/// Bila tidak ada tenggat, kartu berubah jadi ajakan membuka mata pelajaran.
/// Gaya: gradasi maroon tua → maroon terang, ikon status dalam kotak, tombol transparan.
class _FokusCard extends StatelessWidget {
  const _FokusCard({required this.item, required this.totalTenggat});

  final _ItemTenggat? item;
  final int totalTenggat;

  @override
  Widget build(BuildContext context) {
    final it = item;
    final terlambat = it != null && it.terlambat;
    final judulKartu = it == null ? 'Semua tugas sudah beres' : (terlambat ? 'Segera kumpulkan' : 'Kerjakan berikutnya');
    final isi = it == null ? 'Tidak ada tugas atau kuis yang menunggu' : it.judul;
    final keterangan = it == null ? 'Lanjutkan belajar dari materi' : '${it.jenis} · ${it.sisaWaktu}';
    final labelTombol = it == null ? 'Buka Mata Pelajaran' : (it.bisaDibuka ? 'Kerjakan Sekarang' : 'Lihat Jadwal Kuis');
    final path = it == null ? '/murid/materi' : it.path;
    final warna = terlambat
        ? const [Color(0xFFEF4444), Color(0xFFB91C1C)]
        : const [Color(0xFF731B24), Color(0xFFA1323F)];
    final warnaIkon = terlambat ? const Color(0xFFF87171) : const Color(0xFF22C55E);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: warna, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: warna.last.withValues(alpha: 0.30), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: warnaIkon, borderRadius: BorderRadius.circular(7)),
                child: Icon(
                  it == null ? Icons.check_rounded : (terlambat ? Icons.priority_high_rounded : Icons.flag_rounded),
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(judulKartu, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
              ),
              if (totalTenggat > 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: Text('$totalTenggat menunggu', style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isi,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.25),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(it == null ? Icons.menu_book_rounded : Icons.schedule_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 6),
              Expanded(child: Text(keterangan, style: const TextStyle(color: Colors.white, fontSize: 14))),
            ],
          ),
          const SizedBox(height: 18),
          Material(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(30),
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => context.push(path),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 24),
                    Expanded(
                      child: Text(
                        labelTombol,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris tenggat berikutnya dengan label sisa waktu berwarna.
class _TenggatTile extends StatelessWidget {
  const _TenggatTile({required this.item});

  final _ItemTenggat item;

  @override
  Widget build(BuildContext context) {
    final warnaLabel = item.terlambat
        ? const Color(0xFFDC2626)
        : item.mendesak
            ? const Color(0xFFEA580C)
            : const Color(0xFF731B24);

    return _CardShell(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: const Color(0xFFF1DFE1), borderRadius: BorderRadius.circular(12)),
          child: Icon(item.icon, color: const Color(0xFF731B24), size: 22),
        ),
        title: Text(item.judul, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(item.jenis, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: warnaLabel.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
          child: Text(item.sisaWaktu, style: TextStyle(color: warnaLabel, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        onTap: () => context.push(item.path),
      ),
    );
  }
}

/// Kartu "Jadwal Terdekat" dengan kalender bulan yang bisa ditap — tanggal
/// dengan titik maroon berarti ada pertemuan online terjadwal (data dari GET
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
                  color: _expanded ? const Color(0xFF731B24) : Colors.grey,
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
                    color: terpilih ? const Color(0xFF731B24) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: hariIni && !terpilih ? Border.all(color: const Color(0xFF731B24)) : null,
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
                            color: terpilih ? Colors.white : const Color(0xFF731B24),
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

/// Ikon menu berwarna: kotak rounded bergradasi dengan ikon putih di tengah.
/// Tiap menu punya warna sendiri supaya mudah dikenali tanpa membaca label.
class _IkonWarna extends StatelessWidget {
  const _IkonWarna({required this.icon, required this.warna, this.ukuran = 64});

  final IconData icon;
  final List<Color> warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: warna, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(ukuran * 0.28),
        boxShadow: [BoxShadow(color: warna.last.withValues(alpha: 0.30), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Icon(icon, color: Colors.white, size: ukuran * 0.5),
    );
  }
}

const _ungu = [Color(0xFFA78BFA), Color(0xFF6366F1)];
const _oranye = [Color(0xFFFDBA74), Color(0xFFF472B6)];
const _hijau = [Color(0xFF86EFAC), Color(0xFF16A34A)];
const _emas = [Color(0xFFFDE68A), Color(0xFFF59E0B)];
const _biru = [Color(0xFF7DD3FC), Color(0xFF2563EB)];
const _merah = [Color(0xFFFCA5A5), Color(0xFFF97316)];
const _maroon = [Color(0xFFC0505C), Color(0xFF731B24)];

/// Grid "Menu Belajar" 2x2 — 4 menu yang paling sering dipakai murid,
/// tiap menu berupa kartu putih besar dengan ikon berwarna.
class _KelaskuGrid extends StatelessWidget {
  const _KelaskuGrid();

  static const _menu = [
    (icon: Icons.menu_book_rounded, label: 'Mata Pelajaran', path: '/murid/materi', warna: _ungu),
    (icon: Icons.edit_note_rounded, label: 'Kuis', path: '/murid/kuis', warna: _oranye),
    (icon: Icons.calendar_month_rounded, label: 'Absensi', path: '/murid/absensi', warna: _hijau),
    (icon: Icons.star_rounded, label: 'Nilai Akhir', path: '/murid/nilai-akhir', warna: _emas),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: _menu.map((m) {
        return _CardShell(
          child: InkWell(
            onTap: () => context.push(m.path),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _IkonWarna(icon: m.icon, warna: m.warna),
                const SizedBox(height: 10),
                Text(m.label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Menu yang jarang dipakai (Progres Belajar, Tagihan, Kartu Siswa, Wisuda),
/// masing-masing kartu sendiri dengan ikon berwarna dan keterangan singkat.
class _LayananLainnya extends StatelessWidget {
  const _LayananLainnya();

  static const _menu = [
    (icon: Icons.trending_up_rounded, label: 'Progres Belajar', ket: 'Lihat perkembangan belajarmu', path: '/murid/progres-belajar', warna: _biru),
    (icon: Icons.account_balance_wallet_rounded, label: 'Tagihan', ket: 'Cek tagihan dan pembayaran', path: '/murid/tagihan', warna: _merah),
    (icon: Icons.badge_rounded, label: 'Kartu Siswa', ket: 'Tampilkan kartu siswa digital', path: '/murid/kartu-siswa', warna: _maroon),
    (icon: Icons.school_rounded, label: 'Pendaftaran Wisuda', ket: 'Daftar wisuda saat sudah lulus', path: '/murid/wisuda', warna: _ungu),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _menu.map((m) {
        return _CardShell(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => context.push(m.path),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _IkonWarna(icon: m.icon, warna: m.warna, ukuran: 48),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(m.ket, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Dua kartu hijau "Poin Kamu" & "Peringkat Kelas", diambil dari
/// GET /murid/leaderboard (akumulasi skor kuis). Tap untuk buka papan
/// peringkat lengkap kelasnya.
class _GamifikasiCard extends StatelessWidget {
  const _GamifikasiCard({required this.leaderboard});

  final Leaderboard? leaderboard;

  @override
  Widget build(BuildContext context) {
    final lb = leaderboard;
    final poin = lb != null ? '${lb.poinSaya} Poin' : '...';
    final peringkat = lb?.peringkatSaya != null ? '#${lb!.peringkatSaya}' : '-';
    final dari = lb?.peringkatSaya != null ? 'dari ${lb!.totalMurid} murid' : 'Belum ada nilai kuis';

    return Row(
      children: [
        Expanded(
          child: _kartu(
            context,
            warna: const [Color(0xFFC0505C), Color(0xFF731B24)],
            ikon: Icons.emoji_events_rounded,
            label: 'Poin Kamu',
            nilai: poin,
            bawah: 'Dari skor kuis',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _kartu(
            context,
            warna: const [Color(0xFFFBBF24), Color(0xFFD97706)],
            ikon: Icons.military_tech_rounded,
            label: 'Peringkat Kelas',
            nilai: peringkat,
            bawah: dari,
          ),
        ),
      ],
    );
  }

  Widget _kartu(
    BuildContext context, {
    required List<Color> warna,
    required IconData ikon,
    required String label,
    required String nilai,
    required String bawah,
  }) {
    return Material(
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: warna, begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: InkWell(
          onTap: () => context.push('/murid/leaderboard'),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: Icon(ikon, color: warna.last, size: 22),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(nilai, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(bawah, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
      // Material transparan supaya efek sentuh ListTile di dalam kartu terlihat.
      child: padding == null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Material(type: MaterialType.transparency, child: child),
            )
          : child,
    );
  }
}
