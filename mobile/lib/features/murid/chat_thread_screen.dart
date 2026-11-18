import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../features/auth/auth_controller.dart';
import '../../models/chat.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';

/// Ruang obrolan personal 1:1 dengan satu lawan bicara (guru pengajar, teman
/// sekelas, dsb — lihat backend ChatController untuk aturan siapa boleh
/// dihubungi siapa). Berbeda dari tab Diskusi per-mapel (forum publik
/// terlihat semua peserta kelas) — pesan di sini hanya terlihat oleh dua
/// pengguna yang bersangkutan.
///
/// Fitur: cari pesan dalam percakapan, pin pesan penting, hapus pesan (untuk
/// saya saja / untuk semua orang / pilih beberapa sekaligus), dan centang
/// status dibaca ala WhatsApp — implementasi sama persis dengan versi guru
/// (lib/features/guru/chat_thread_screen.dart).
class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({super.key, required this.lawanId, required this.lawanNama, this.lawanAvatarUrl, this.peran});

  final int lawanId;
  final String lawanNama;
  final String? lawanAvatarUrl;
  final String? peran;

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  final _controller = TextEditingController();
  final _cariController = TextEditingController();
  final _scrollController = ScrollController();
  List<ChatMessage> _pesan = [];
  bool _loading = true;
  bool _mengirim = false;
  String? _error;

  bool _cariAktif = false;
  Timer? _cariDebounce;

  bool _modePilih = false;
  final Set<int> _terpilih = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _cariController.dispose();
    _scrollController.dispose();
    _cariDebounce?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final q = _cariController.text.trim();
      final res = await ApiClient.instance.dio.get(
        '/chat/${widget.lawanId}',
        queryParameters: q.isNotEmpty ? {'q': q} : null,
      );
      final data = (res.data['data'] as List).map((e) => ChatMessage.fromJson(e)).toList();
      setState(() {
        _pesan = data;
        _loading = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollKeBawah());
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat percakapan.';
        _loading = false;
      });
    }
  }

  void _onCariBerubah(String _) {
    _cariDebounce?.cancel();
    _cariDebounce = Timer(const Duration(milliseconds: 400), _load);
  }

  void _scrollKeBawah() {
    if (!_scrollController.hasClients) return;
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  Future<void> _kirim() async {
    final teks = _controller.text.trim();
    if (teks.isEmpty || _mengirim) return;
    setState(() => _mengirim = true);
    try {
      final res = await ApiClient.instance.dio.post('/chat/${widget.lawanId}', data: {'pesan': teks});
      setState(() {
        _pesan.add(ChatMessage.fromJson(res.data['data']));
        _controller.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollKeBawah());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengirim pesan.')));
      }
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  Future<void> _togglePin(ChatMessage p) async {
    try {
      await ApiClient.instance.dio.post('/chat/${widget.lawanId}/pesan/${p.id}/pin');
      _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengubah status pin.')));
      }
    }
  }

  Future<void> _hapus(List<int> ids, String mode) async {
    try {
      await ApiClient.instance.dio.post('/chat/${widget.lawanId}/hapus', data: {'ids': ids, 'mode': mode});
      setState(() {
        _modePilih = false;
        _terpilih.clear();
      });
      _load();
    } catch (e) {
      if (mounted) {
        final pesanError = e is Exception ? e.toString() : 'Gagal menghapus pesan.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesanError)));
      }
    }
  }

  void _bukaMenuPesan(ChatMessage p, int muridId) {
    final milikSaya = p.pengirimId == muridId;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(p.pinned ? Icons.push_pin_outlined : Icons.push_pin),
              title: Text(p.pinned ? 'Lepas pin' : 'Pin pesan'),
              onTap: () {
                Navigator.pop(ctx);
                _togglePin(p);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus untuk saya'),
              onTap: () {
                Navigator.pop(ctx);
                _hapus([p.id], 'for_me');
              },
            ),
            if (milikSaya)
              ListTile(
                leading: const Icon(Icons.delete_forever_outlined, color: Colors.redAccent),
                title: const Text('Hapus untuk semua orang', style: TextStyle(color: Colors.redAccent)),
                onTap: () {
                  Navigator.pop(ctx);
                  _hapus([p.id], 'for_everyone');
                },
              ),
            ListTile(
              leading: const Icon(Icons.checklist),
              title: const Text('Pilih beberapa pesan...'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _modePilih = true;
                  _terpilih
                    ..clear()
                    ..add(p.id);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muridId = context.read<AuthController>().user?.id;
    final pesanDipin = _pesan.where((p) => p.pinned && p.dihapusUntukSemuaAt == null).toList();
    final semuaTerpilihMilikSaya = _terpilih.every(
      (id) => _pesan.firstWhere((p) => p.id == id, orElse: () => _pesan.first).pengirimId == muridId,
    );

    return Scaffold(
      appBar: MuridAppBar(
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(_cariAktif ? 96 : 56),
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_modePilih)
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF0D9488),
                        backgroundImage: widget.lawanAvatarUrl != null ? NetworkImage(widget.lawanAvatarUrl!) : null,
                        child: widget.lawanAvatarUrl == null
                            ? Text(
                                widget.lawanNama.isNotEmpty ? widget.lawanNama[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.lawanNama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            Text(widget.peran ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.search, color: _cariAktif ? const Color(0xFF0D9488) : Colors.grey, size: 20),
                        onPressed: () => setState(() {
                          _cariAktif = !_cariAktif;
                          if (!_cariAktif) {
                            _cariController.clear();
                            _load();
                          }
                        }),
                      ),
                      IconButton(
                        icon: const Icon(Icons.checklist, color: Colors.grey, size: 20),
                        onPressed: () => setState(() => _modePilih = true),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _modePilih = false;
                          _terpilih.clear();
                        }),
                      ),
                      Expanded(
                        child: Text('${_terpilih.length} dipilih', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      TextButton(
                        onPressed: _terpilih.isEmpty ? null : () => _hapus(_terpilih.toList(), 'for_me'),
                        child: const Text('Untuk saya', style: TextStyle(fontSize: 12)),
                      ),
                      if (semuaTerpilihMilikSaya)
                        TextButton(
                          onPressed: _terpilih.isEmpty ? null : () => _hapus(_terpilih.toList(), 'for_everyone'),
                          child: const Text('Untuk semua', style: TextStyle(fontSize: 12, color: Colors.redAccent)),
                        ),
                    ],
                  ),
                if (_cariAktif && !_modePilih)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: TextField(
                      controller: _cariController,
                      autofocus: true,
                      onChanged: _onCariBerubah,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Cari kata dalam percakapan ini...',
                        isDense: true,
                        prefixIcon: const Icon(Icons.search, size: 18),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (pesanDipin.isNotEmpty && !_cariAktif)
            Container(
              width: double.infinity,
              color: Colors.amber.shade50,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.push_pin, size: 14, color: Colors.orange),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      pesanDipin.last.pesan ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.orange.shade800),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text(_error!, style: const TextStyle(color: Colors.grey)))
                    : _pesan.isEmpty
                        ? Center(
                            child: Text(
                              _cariController.text.trim().isNotEmpty ? 'Tidak ada pesan yang cocok.' : 'Belum ada pesan. Mulai obrolan Anda.',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.all(16),
                              itemCount: _pesan.length,
                              itemBuilder: (context, i) {
                                final p = _pesan[i];
                                final milikSaya = p.pengirimId == muridId;
                                final dihapusUntukSemua = p.dihapusUntukSemuaAt != null;
                                return GestureDetector(
                                  onTap: _modePilih
                                      ? () => setState(() {
                                            if (_terpilih.contains(p.id)) {
                                              _terpilih.remove(p.id);
                                            } else {
                                              _terpilih.add(p.id);
                                            }
                                          })
                                      : null,
                                  onLongPress: dihapusUntukSemua || _modePilih ? null : () => _bukaMenuPesan(p, muridId ?? 0),
                                  child: Row(
                                    mainAxisAlignment: milikSaya ? MainAxisAlignment.end : MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (_modePilih) ...[
                                        Checkbox(
                                          value: _terpilih.contains(p.id),
                                          onChanged: (_) => setState(() {
                                            if (_terpilih.contains(p.id)) {
                                              _terpilih.remove(p.id);
                                            } else {
                                              _terpilih.add(p.id);
                                            }
                                          }),
                                        ),
                                      ],
                                      Flexible(
                                        child: Container(
                                          margin: const EdgeInsets.only(bottom: 10),
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.68),
                                          decoration: BoxDecoration(
                                            color: milikSaya ? const Color(0xFF0D9488) : Colors.grey.shade200,
                                            borderRadius: BorderRadius.only(
                                              topLeft: const Radius.circular(14),
                                              topRight: const Radius.circular(14),
                                              bottomLeft: Radius.circular(milikSaya ? 14 : 2),
                                              bottomRight: Radius.circular(milikSaya ? 2 : 14),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                dihapusUntukSemua ? 'Pesan telah dihapus' : (p.pesan ?? ''),
                                                style: TextStyle(
                                                  color: dihapusUntukSemua
                                                      ? (milikSaya ? Colors.white70 : Colors.grey.shade600)
                                                      : (milikSaya ? Colors.white : Colors.black87),
                                                  fontStyle: dihapusUntukSemua ? FontStyle.italic : FontStyle.normal,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  if (p.pinned && !dihapusUntukSemua) ...[
                                                    Icon(Icons.push_pin, size: 10, color: milikSaya ? Colors.white70 : Colors.grey.shade600),
                                                    const SizedBox(width: 3),
                                                  ],
                                                  Text(
                                                    _formatJam(p.createdAt),
                                                    style: TextStyle(color: milikSaya ? Colors.white70 : Colors.grey, fontSize: 10),
                                                  ),
                                                  if (milikSaya && !dihapusUntukSemua) ...[
                                                    const SizedBox(width: 3),
                                                    Icon(
                                                      p.dibacaAt != null ? Icons.done_all : Icons.done,
                                                      size: 12,
                                                      color: Colors.white70,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Tulis pesan...',
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                      onSubmitted: (_) => _kirim(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: const Color(0xFF0D9488),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _mengirim ? null : _kirim,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: _mengirim
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.send, color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  String _formatJam(DateTime dt) {
    final local = dt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
