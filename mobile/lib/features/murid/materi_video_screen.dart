import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../../core/api_client.dart';
import '../../core/constants.dart';
import '../../core/storage/secure_storage.dart';

/// Pemutar video materi di dalam aplikasi. Progres "hadir" otomatis HANYA
/// dicatat saat video benar-benar diputar sampai selesai (>=98% durasi) —
/// bukan saat baru dibuka — lihat POST /murid/materi/{id}/selesai-tonton.
/// Videonya di-stream lewat endpoint backend yang sama-sama dilindungi
/// auth:sanctum (GET /murid/materi/{id}/stream), jadi token diselipkan lewat
/// httpHeaders, bukan query string.
class MateriVideoScreen extends StatefulWidget {
  const MateriVideoScreen({super.key, required this.materiId, required this.judul});

  final int materiId;
  final String judul;

  @override
  State<MateriVideoScreen> createState() => _MateriVideoScreenState();
}

class _MateriVideoScreenState extends State<MateriVideoScreen> {
  VideoPlayerController? _controller;
  bool _selesaiTercatat = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final token = await SecureStorage.instance.accessToken;
    final url = '${AppConstants.apiBaseUrl}/murid/materi/${widget.materiId}/stream';
    final controller = VideoPlayerController.networkUrl(
      Uri.parse(url),
      httpHeaders: {if (token != null) 'Authorization': 'Bearer $token'},
    );
    try {
      await controller.initialize();
      controller.addListener(_cekSelesai);
      if (mounted) setState(() => _controller = controller);
      controller.play();
    } catch (_) {
      if (mounted) setState(() => _error = true);
    }
  }

  void _cekSelesai() {
    final c = _controller;
    if (c == null || _selesaiTercatat) return;
    final posisi = c.value.position;
    final durasi = c.value.duration;
    if (durasi.inMilliseconds > 0 && posisi.inMilliseconds >= durasi.inMilliseconds * 0.98) {
      _selesaiTercatat = true;
      ApiClient.instance.dio.post('/murid/materi/${widget.materiId}/selesai-tonton').ignore();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_cekSelesai);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.judul, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: _error
            ? const Text('Gagal memuat video.', style: TextStyle(color: Colors.white))
            : _controller == null || !_controller!.value.isInitialized
                ? const CircularProgressIndicator(color: Colors.white)
                : AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        VideoPlayer(_controller!),
                        VideoProgressIndicator(_controller!, allowScrubbing: true, colors: const VideoProgressColors(playedColor: Color(0xFF0D9488))),
                      ],
                    ),
                  ),
      ),
      floatingActionButton: _controller == null
          ? null
          : AnimatedBuilder(
              animation: _controller!,
              builder: (context, _) => FloatingActionButton(
                backgroundColor: const Color(0xFF0D9488),
                onPressed: () => _controller!.value.isPlaying ? _controller!.pause() : _controller!.play(),
                child: Icon(_controller!.value.isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white),
              ),
            ),
    );
  }
}
