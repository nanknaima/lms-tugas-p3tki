import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

const _kuotaBytes = 100 * 1024 * 1024; // 100MB — sesuai permintaan, ditampilkan sebagai batas kuota.

class _MediaItem {
  _MediaItem({
    required this.judul,
    required this.mapel,
    required this.fileName,
    required this.fileUrl,
    required this.sizeBytes,
    required this.waktu,
  });

  final String? judul;
  final String? mapel;
  final String fileName;
  final String fileUrl;
  final int sizeBytes;
  final String? waktu;

  factory _MediaItem.fromJson(Map<String, dynamic> json) => _MediaItem(
        judul: json['judul'],
        mapel: json['mapel'],
        fileName: json['file_name'] ?? '-',
        fileUrl: json['file_url'] ?? '',
        sizeBytes: json['size_bytes'] ?? 0,
        waktu: json['waktu'],
      );
}

/// "Media Library" — item menu dropdown akun, dipakai murid maupun guru.
/// Menampilkan file yang tersimpan di storage milik pengguna login — murid:
/// file yang diunggah saat mengumpulkan tugas; guru: file materi & lampiran
/// tugas yang ia unggah sendiri (lihat backend MediaLibraryController, yang
/// membedakan sumber datanya per role). Opsi "hubungkan ke Google Drive" &
/// "terhubung ke Firebase" TIDAK
/// benar-benar terkoneksi — proyek ini belum punya kredensial OAuth Google
/// Cloud maupun proyek Firebase aktif (lihat main.dart, inisialisasi Firebase
/// masih di-comment). Popup di bawah menjelaskan ini apa adanya, bukan berpura-pura tersambung.
class MediaLibraryScreen extends StatefulWidget {
  const MediaLibraryScreen({
    super.key,
    this.appBar = const MuridAppBar(),
    this.bottomNavigationBar = const AppBottomNav(currentIndex: 3),
  });

  /// Guru memakai [GuruAppBar] + tanpa bottom nav lewat parameter ini,
  /// supaya screen ini tidak perlu diduplikasi untuk dua role — sumber file
  /// yang ditampilkan otomatis mengikuti role (lihat backend MediaLibraryController).
  final PreferredSizeWidget appBar;
  final Widget? bottomNavigationBar;

  @override
  State<MediaLibraryScreen> createState() => _MediaLibraryScreenState();
}

class _MediaLibraryScreenState extends State<MediaLibraryScreen> {
  List<_MediaItem> _items = [];
  int _usedBytes = 0;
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
      final res = await ApiClient.instance.dio.get('/media-library');
      final data = (res.data['data'] as List).map((e) => _MediaItem.fromJson(e)).toList();
      setState(() {
        _items = data;
        _usedBytes = res.data['used_bytes'] ?? 0;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat media library.';
        _loading = false;
      });
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _tanyaHubungkanGoogleDrive() async {
    final hubungkan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hubungkan ke Google Drive?'),
        content: const Text(
          'File di Media Library akan disinkronkan ke Google Drive akun Anda. Anda perlu memberi izin akses saat login Google.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Tidak')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF731B24)),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Ya, hubungkan'),
          ),
        ],
      ),
    );
    if (hubungkan == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Integrasi Google Drive belum tersedia — proyek ini belum punya kredensial OAuth Google Cloud.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final persen = (_usedBytes / _kuotaBytes).clamp(0.0, 1.0);

    return Scaffold(
      appBar: widget.appBar,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const PageHeading('Media Library'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Memori Terpakai', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      Text(
                        '${_formatSize(_usedBytes)} / ${_formatSize(_kuotaBytes)}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: persen,
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      color: persen > 0.9 ? Colors.red : const Color(0xFF731B24),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _tanyaHubungkanGoogleDrive,
              icon: const Icon(Icons.cloud_outlined),
              label: const Text('Hubungkan ke Google Drive'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF731B24),
                side: const BorderSide(color: Color(0xFF731B24)),
                minimumSize: const Size.fromHeight(44),
              ),
            ),
            const SizedBox(height: 20),
            const Text('File Terunggah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator()))
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
              )
            else if (_items.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: Text('Belum ada file yang diunggah.', style: TextStyle(color: Colors.grey))),
              )
            else
              ..._items.map((item) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFF1DFE1),
                        child: Icon(Icons.insert_drive_file_outlined, color: Color(0xFF731B24)),
                      ),
                      title: Text(item.fileName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                      subtitle: Text(
                        '${item.judul ?? '-'}${item.mapel != null ? " · ${item.mapel}" : ""}\n${_formatSize(item.sizeBytes)}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      isThreeLine: true,
                    ),
                  )),
          ],
        ),
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }
}
