import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/api_client.dart';
import '../../../models/materi.dart';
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
  int? _mengunduhId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/murid/materi', queryParameters: {'mapel_id': widget.mapelId});
      final list = (res.data['data']['data'] as List).map((e) => Materi.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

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

    // pdf/ppt/docx/gambar — unduh lewat endpoint terautentikasi (bukan
    // file_url mentah) supaya memicu absensi otomatis "hadir".
    setState(() => _mengunduhId = materi.id);
    try {
      final res = await ApiClient.instance.dio.get(
        '/murid/materi/${materi.id}/download',
        options: Options(responseType: ResponseType.bytes),
      );
      final ekstensi = {'pdf': 'pdf', 'ppt': 'pptx', 'docx': 'docx', 'gambar': 'jpg'}[materi.tipe] ?? 'bin';
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/materi-${materi.id}.$ekstensi');
      await file.writeAsBytes(res.data as List<int>);
      await OpenFilex.open(file.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengunduh materi.')));
      }
    } finally {
      if (mounted) setState(() => _mengunduhId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          children: const [
            SizedBox(height: 80),
            Center(child: Text('Belum ada materi.', style: TextStyle(color: Colors.grey))),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final m = _items[i];
          final mengunduh = _mengunduhId == m.id;
          return Card(
            child: ListTile(
              leading: Icon(_iconFor(m.tipe), color: const Color(0xFF0D9488)),
              title: Text(m.judul),
              subtitle: m.deskripsi != null && m.tipe != 'teks'
                  ? Text(m.deskripsi!, maxLines: 2, overflow: TextOverflow.ellipsis)
                  : null,
              trailing: mengunduh
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : null,
              onTap: mengunduh ? null : () => _buka(m),
            ),
          );
        },
      ),
    );
  }
}
