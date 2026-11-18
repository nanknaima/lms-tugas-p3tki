import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../models/chat.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import 'chat_thread_screen.dart';

/// Chat personal (1:1) untuk guru — bisa ke sesama guru (bebas, tanpa batas
/// kelas) maupun ke murid yang diajar (mapel yang diampu guru ybs). Sama
/// seperti versi murid, hanya perlu akun LMS, tidak perlu nomor HP. Backend
/// yang dipakai sama persis: ChatController generik (lihat juga
/// lib/features/murid/chats_screen.dart untuk versi murid).
class GuruChatsScreen extends StatefulWidget {
  const GuruChatsScreen({super.key});

  @override
  State<GuruChatsScreen> createState() => _GuruChatsScreenState();
}

class _GuruChatsScreenState extends State<GuruChatsScreen> {
  List<ChatKontak> _kontak = [];
  bool _loading = true;
  String? _error;
  bool _mencari = false;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiClient.instance.dio.get('/chat/kontak');
      final data = (res.data['data'] as List).map((e) => ChatKontak.fromJson(e)).toList();
      setState(() {
        _kontak = data;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat daftar chat.';
        _loading = false;
      });
    }
  }

  Future<void> _hapusPercakapan(ChatKontak k) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Percakapan'),
        content: Text('Hapus seluruh percakapan dengan ${k.nama}? Riwayat ini akan hilang dari daftar Anda (${k.nama} tetap bisa melihatnya).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (konfirmasi != true) return;
    try {
      await ApiClient.instance.dio.post('/chat/${k.id}/hapus-semua');
      _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus percakapan.')));
      }
    }
  }

  void _bukaObrolan(ChatKontak k) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => GuruChatThreadScreen(lawanId: k.id, lawanNama: k.nama, lawanAvatarUrl: k.avatarUrl, peran: k.peran),
          ),
        )
        .then((_) => _load());
  }

  void _bukaChatBaru() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mulai Chat Baru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                const Text('Pilih sesama guru atau murid yang Anda ajar.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 12),
                if (_kontak.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('Belum ada kontak yang tersedia untuk chat.', style: TextStyle(color: Colors.grey)),
                  )
                else
                  ..._kontak.map((k) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF0D9488),
                          backgroundImage: k.avatarUrl != null ? NetworkImage(k.avatarUrl!) : null,
                          child: k.avatarUrl == null
                              ? Text(k.nama.isNotEmpty ? k.nama[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white))
                              : null,
                        ),
                        title: Text(k.nama, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(k.peran),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _bukaObrolan(k);
                        },
                      )),
              ],
            ),
          ),
        );
      },
    );
  }

  List<ChatKontak> get _hasilFilter {
    if (_query.trim().isEmpty) return _kontak;
    final q = _query.toLowerCase();
    return _kontak.where((k) => k.nama.toLowerCase().contains(q) || k.peran.toLowerCase().contains(q)).toList();
  }

  String _formatWaktu(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final sekarang = DateTime.now();
    if (local.year == sekarang.year && local.month == sekarang.month && local.day == sekarang.day) {
      return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    }
    return '${local.day}/${local.month}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GuruAppBar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                const Expanded(child: PageHeading('Chats')),
                IconButton(
                  tooltip: 'Cari chat',
                  icon: Icon(_mencari ? Icons.close : Icons.search, color: const Color(0xFF0D9488)),
                  onPressed: () => setState(() {
                    _mencari = !_mencari;
                    if (!_mencari) {
                      _searchController.clear();
                      _query = '';
                    }
                  }),
                ),
              ],
            ),
          ),
          if (_mencari)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Cari nama...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? ListView(
                          children: [
                            const SizedBox(height: 80),
                            Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
                          ],
                        )
                      : _hasilFilter.isEmpty
                          ? ListView(
                              children: [
                                const SizedBox(height: 60),
                                Center(
                                  child: Text(
                                    _kontak.isEmpty ? 'Belum ada kontak untuk memulai chat.' : 'Tidak ada hasil untuk "$_query".',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                              itemCount: _hasilFilter.length,
                              separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                              itemBuilder: (context, i) {
                                final k = _hasilFilter[i];
                                final adaPesan = k.pesanTerakhir != null;
                                return ListTile(
                                  leading: CircleAvatar(
                                    radius: 26,
                                    backgroundColor: const Color(0xFF0D9488),
                                    backgroundImage: k.avatarUrl != null ? NetworkImage(k.avatarUrl!) : null,
                                    child: k.avatarUrl == null
                                        ? Text(
                                            k.nama.isNotEmpty ? k.nama[0].toUpperCase() : '?',
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          )
                                        : null,
                                  ),
                                  title: Text(k.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text(
                                    adaPesan ? k.pesanTerakhir! : '${k.peran} · Ketuk untuk mulai chat',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: adaPesan ? Colors.black87 : Colors.grey, fontSize: 12.5),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (k.waktuTerakhir != null)
                                        Text(_formatWaktu(k.waktuTerakhir), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                      if (k.belumDibaca > 0) ...[
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                          decoration: BoxDecoration(color: const Color(0xFF0D9488), borderRadius: BorderRadius.circular(10)),
                                          child: Text('${k.belumDibaca}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  onTap: () => _bukaObrolan(k),
                                  onLongPress: adaPesan ? () => _hapusPercakapan(k) : null,
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaChatBaru,
        backgroundColor: const Color(0xFF0D9488),
        tooltip: 'Chat baru',
        child: const Icon(Icons.add_comment_outlined, color: Colors.white),
      ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: 2),
    );
  }
}
