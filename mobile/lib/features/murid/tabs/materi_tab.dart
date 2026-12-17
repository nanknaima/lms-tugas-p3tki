import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/api_client.dart';
import '../../../models/materi.dart';
import '../../../widgets/state_view.dart';
import '../materi_video_screen.dart';

/// Tab "Materi" di halaman detail mapel — daftar materi pembelajaran (PDF, video,
/// link, teks, ppt, docx, gambar) yang bisa dibuka/diunduh murid. File (pdf/
/// ppt/docx/gambar) diunduh lewat endpoint terautentikasi (bukan url_launcher
/// langsung ke file_url) supaya (a) benar-benar bisa diautentikasi & (b)
/// memicu absensi otomatis "hadir" saat murid mengunduh — lihat
/// AbsensiOtomatisService di backend. Video diputar di dalam aplikasi lewat
/// [MateriVideoScreen] supaya progres "selesai ditonton" bisa terdeteksi.
class MateriTab extends StatefulWidget {
  const MateriTab({super.key, required this.mapelId});

  final int mapelId;

  @override
  State<MateriTab> createState() => _MateriTabState();
}

class _MateriTabState extends State<MateriTab> {
  List<Materi> _items = [];
  bool _loading = true;
  bool _gagal = false;
  int? _mengunduhId;

  /// ID materi file yang sudah tersimpan di HP (bisa dibuka tanpa internet).
  Set<int> _tersimpan = {};

  static const _tipeFile = {'pdf', 'ppt', 'docx', 'gambar'};
  static const _ekstensi = {'pdf': 'pdf', 'ppt': 'pptx', 'docx': 'docx', 'gambar': 'jpg'};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _gagal = false;
    });
    try {
      final res = await ApiClient.instance.dio.get('/murid/materi', queryParameters: {'mapel_id': widget.mapelId});
      final list = (res.data['data']['data'] as List).map((e) => Materi.fromJson(e)).toList();
      final tersimpan = <int>{};
      for (final m in list.where((m) => _tipeFile.contains(m.tipe))) {
        if (await (await _fileLokal(m)).exists()) tersimpan.add(m.id);
      }
      setState(() {
        _items = list;
        _tersimpan = tersimpan;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _gagal = true;
      });
    }
  }

  /// Lokasi file materi di penyimpanan aplikasi (bukan folder sementara),
  /// supaya tetap ada setelah aplikasi ditutup dan bisa dibuka saat offline.
  Future<File> _fileLokal(Materi m) async {
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/materi');
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}/materi-${m.id}.${_ekstensi[m.tipe] ?? 'bin'}');
  }

  String _labelTipe(String tipe) =>
      const {
        'pdf': 'PDF',
        'video': 'Video',
        'link': 'Link',
        'teks': 'Bacaan',
        'ppt': 'Presentasi',
        'docx': 'Dokumen',
        'gambar': 'Gambar',
      }[tipe] ??
      tipe;

  IconData _iconFor(String tipe) {
    switch (tipe) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'video':
        return Icons.play_circle_outline;
      case 'link':
        return Icons.link;
      case 'teks':
        return Icons.article_outlined;
      case 'ppt':
        return Icons.slideshow;
      case 'docx':
        return Icons.description;
      case 'gambar':
        return Icons.image_outlined;
      default:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _buka(Materi materi) async {
    if (materi.tipe == 'teks') {
      showModalBottomSheet(
        context: context,
        builder: (_) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(materi.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Text(materi.deskripsi ?? 'Tidak ada konten.'),
              const SizedBox(height: 12),
            ],
          ),
        ),
      );
      return;
    }

    if (materi.tipe == 'video') {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MateriVideoScreen(materiId: materi.id, judul: materi.judul)),
      );
      return;
    }

    if (materi.tipe == 'link') {
      if (materi.fileUrl == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link belum tersedia.')));
        return;
      }
      final uri = Uri.parse(materi.fileUrl!);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak bisa membuka link ini.')));
      }
      return;
    }

    // pdf/ppt/docx/gambar — bila sudah tersimpan di HP, langsung buka tanpa
    // internet. Bila belum, unduh lewat endpoint terautentikasi (bukan
    // file_url mentah) supaya memicu absensi otomatis "hadir", lalu simpan.
    final file = await _fileLokal(materi);
    if (await file.exists()) {
      await OpenFilex.open(file.path);
      return;
    }
    setState(() => _mengunduhId = materi.id);
    try {
      final res = await ApiClient.instance.dio.get(
        '/murid/materi/${materi.id}/download',
        options: Options(responseType: ResponseType.bytes),
      );
      await file.writeAsBytes(res.data as List<int>);
      if (mounted) {
        setState(() => _tersimpan = {..._tersimpan, materi.id});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Materi tersimpan di HP. Lain kali bisa dibuka tanpa internet.')),
        );
      }
      await OpenFilex.open(file.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Materi belum bisa diunduh. Periksa koneksi internet, lalu coba lagi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _mengunduhId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_gagal) return RefreshIndicator(onRefresh: _load, child: StateView.gagal(onCobaLagi: _load));
    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: const StateView(
          icon: Icons.menu_book_outlined,
          judul: 'Belum ada materi',
          pesan: 'Guru belum mengunggah materi untuk mata pelajaran ini. Materi baru akan muncul di sini.',
        ),
      );
    }
    const maroon = Color(0xFF731B24);
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final m = _items[i];
          final mengunduh = _mengunduhId == m.id;
          final isFile = _tipeFile.contains(m.tipe);
          final tersimpan = _tersimpan.contains(m.id);

          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: mengunduh ? null : () => _buka(m),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: const Color(0xFFF1DFE1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(_iconFor(m.tipe), color: maroon),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.judul, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          if (m.deskripsi != null && m.deskripsi!.isNotEmpty && m.tipe != 'teks') ...[
                            const SizedBox(height: 4),
                            Text(
                              m.deskripsi!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _Label(_labelTipe(m.tipe), warna: Colors.grey.shade700),
                              if (tersimpan) const _Label('Tersimpan di HP', warna: maroon, icon: Icons.offline_pin_rounded),
                              if (!isFile && m.tipe != 'teks') _Label('Perlu internet', warna: Colors.grey.shade600, icon: Icons.wifi),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 40,
                      height: 44,
                      child: Center(
                        child: mengunduh
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : Icon(
                                isFile
                                    ? (tersimpan ? Icons.folder_open_rounded : Icons.download_rounded)
                                    : Icons.chevron_right,
                                color: isFile ? maroon : Colors.grey,
                                semanticLabel: isFile ? (tersimpan ? 'Buka' : 'Unduh') : 'Buka',
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Label kecil berbentuk pil untuk info materi (jenis, status offline).
class _Label extends StatelessWidget {
  const _Label(this.teks, {required this.warna, this.icon});

  final String teks;
  final Color warna;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: warna.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: warna), const SizedBox(width: 4)],
          Text(teks, style: TextStyle(fontSize: 12, color: warna, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}