import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/api_client.dart';
import '../../../models/diskusi.dart';
import '../../../widgets/emoji_picker_sheet.dart';
import '../../auth/auth_controller.dart';

const List<String> _reaksiEmoji = ['👍', '❤️', '😂', '😮', '😢', '🙏'];

/// Tab "Diskusi" di halaman detail mapel — forum komentar per mata pelajaran,
/// lengkap dengan reaksi emoji & hapus komentar sendiri.
class DiskusiTab extends StatefulWidget {
  const DiskusiTab({super.key, required this.mapelId});

  final int mapelId;

  @override
  State<DiskusiTab> createState() => _DiskusiTabState();
}

class _DiskusiTabState extends State<DiskusiTab> {
  List<Diskusi> _items = [];
  bool _loading = true;
  bool _sending = false;
  final _pesanCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pesanCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/diskusi', queryParameters: {'mapel_id': widget.mapelId});
      final list = (res.data['data']['data'] as List).map((e) => Diskusi.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _kirim() async {
    final pesan = _pesanCtrl.text.trim();
    if (pesan.isEmpty) return;
    setState(() => _sending = true);
    try {
      final res = await ApiClient.instance.dio.post('/diskusi', data: {
        'mapel_id': widget.mapelId,
        'pesan': pesan,
      });
      final baru = Diskusi.fromJson(res.data['data']);
      setState(() {
        _items = [..._items, baru];
        _sending = false;
      });
      _pesanCtrl.clear();
    } catch (_) {
      setState(() => _sending = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengirim komentar.')),
        );
      }
    }
  }

  Future<void> _hapus(Diskusi item) async {
    try {
      await ApiClient.instance.dio.delete('/diskusi/${item.id}');
      setState(() => _items = _items.where((e) => e.id != item.id).toList());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus komentar.')),
        );
      }
    }
  }

  Future<void> _toggleReaksi(Diskusi item, String emoji) async {
    try {
      final res = await ApiClient.instance.dio.post('/diskusi/${item.id}/reaksi', data: {'emoji': emoji});
      final reaksi = (res.data['data'] as List).map((e) => DiskusiReaksiRingkas.fromJson(e)).toList();
      setState(() {
        _items = _items.map((e) => e.id == item.id ? e.copyWithReaksi(reaksi) : e).toList();
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memberi reaksi.')),
        );
      }
    }
  }

  String _formatWaktu(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final dd = dt.day.toString().padLeft(2, '0');
      final mm = dt.month.toString().padLeft(2, '0');
      final hh = dt.hour.toString().padLeft(2, '0');
      final mn = dt.minute.toString().padLeft(2, '0');
      return '$dd/$mm/${dt.year} $hh:$mn';
    } catch (_) {
      return iso;
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.watch<AuthController>().user?.id;

    return Column(
      children: [
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _items.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        children: const [
                          SizedBox(height: 80),
                          Center(
                            child: Text(
                              'Belum ada diskusi. Jadilah yang pertama berkomentar!',
                              style: TextStyle(color: Colors.grey),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: _items.length,
                        itemBuilder: (context, i) {
                          final item = _items[i];
                          final isMine = myId != null && item.user.id == myId;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 16,
                                        backgroundColor: const Color(0xFF731B24),
                                        backgroundImage: item.user.avatarUrl != null
                                            ? CachedNetworkImageProvider(item.user.avatarUrl!)
                                            : null,
                                        child: item.user.avatarUrl == null
                                            ? Text(
                                                item.user.nama.isNotEmpty ? item.user.nama[0].toUpperCase() : '?',
                                                style: const TextStyle(color: Colors.white, fontSize: 12),
                                              )
                                            : null,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item.user.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                            Text(_formatWaktu(item.createdAt), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                          ],
                                        ),
                                      ),
                                      if (isMine)
                                        PopupMenuButton<String>(
                                          icon: const Icon(Icons.more_vert, size: 18),
                                          onSelected: (v) {
                                            if (v == 'hapus') _hapus(item);
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                                          ],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(item.pesan),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: _reaksiEmoji.map((emoji) {
                                      final ringkas = item.reaksiSummary.where((r) => r.emoji == emoji);
                                      final count = ringkas.isNotEmpty ? ringkas.first.count : 0;
                                      final reacted = ringkas.isNotEmpty ? ringkas.first.reacted : false;
                                      return GestureDetector(
                                        onTap: () => _toggleReaksi(item, emoji),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: reacted ? const Color(0xFFF1DFE1) : Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: reacted ? const Color(0xFF731B24) : Colors.grey.shade300),
                                          ),
                                          child: Text(
                                            count > 0 ? '$emoji $count' : emoji,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      );
                                    }).toList()
                                      ..add(
                                        GestureDetector(
                                          onTap: () async {
                                            final picked = await showEmojiPickerSheet(context);
                                            if (picked != null) _toggleReaksi(item, picked);
                                          },
                                          child: Container(
                                            width: 28,
                                            height: 28,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(color: Colors.grey.shade400),
                                            ),
                                            child: const Icon(Icons.add, size: 14, color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _pesanCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Tulis komentar...',
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    minLines: 1,
                    maxLines: 4,
                  ),
                ),
                const SizedBox(width: 8),
                _sending
                    ? const SizedBox(
                        height: 36,
                        width: 36,
                        child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send, color: Color(0xFF731B24)),
                        onPressed: _kirim,
                      ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
