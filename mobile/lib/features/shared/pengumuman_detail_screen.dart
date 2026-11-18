import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/pengumuman.dart';

/// Halaman detail pengumuman — shared untuk semua role (murid & guru), diakses
/// via tap slide di dashboard. Gambar bisa di-tap untuk diperbesar penuh layar
/// (pinch-to-zoom via InteractiveViewer) — versi mobile dari fitur F3, sama
/// dengan lightbox di web/src/app/pengumuman/[id]/page.tsx.
class PengumumanDetailScreen extends StatefulWidget {
  const PengumumanDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<PengumumanDetailScreen> createState() => _PengumumanDetailScreenState();
}

class _PengumumanDetailScreenState extends State<PengumumanDetailScreen> {
  Pengumuman? _item;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiClient.instance.dio.get('/pengumuman/${widget.id}');
      setState(() => _item = Pengumuman.fromJson(res.data['data']));
    } catch (_) {
      setState(() => _error = true);
    }
  }

  void _bukaLightbox(String url) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black.withValues(alpha: 0.95),
        pageBuilder: (context, _, __) => GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Stack(
                children: [
                  Center(
                    child: InteractiveViewer(
                      minScale: 0.8,
                      maxScale: 4,
                      child: Image.network(url),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    return Scaffold(
      appBar: AppBar(title: Text(item?.judul ?? 'Pengumuman')),
      body: _error
          ? const Center(child: Text('Gagal memuat pengumuman.', style: TextStyle(color: Colors.grey)))
          : item == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (item.gambarUrl != null)
                      GestureDetector(
                        onTap: () => _bukaLightbox(item.gambarUrl!),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(item.gambarUrl!, width: double.infinity, height: 200, fit: BoxFit.cover),
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                              child: const Icon(Icons.zoom_in, color: Colors.white, size: 20),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(item.judul, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                    const SizedBox(height: 10),
                    Text(item.konten ?? '', style: const TextStyle(fontSize: 14, height: 1.5)),
                  ],
                ),
    );
  }
}
