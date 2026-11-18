import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../models/materi_guru.dart';
import '../../models/penugasan.dart';
import '../../widgets/guru_app_bar.dart';
import '../../widgets/guru_bottom_nav.dart';
import '../../widgets/murid_app_bar.dart' show PageHeading;
import '../../widgets/penugasan_field.dart';
import '../auth/auth_controller.dart';

/// Halaman "Materi" guru — kelola materi pembelajaran (list, tambah, edit,
/// hapus), ditargetkan ke kelas tertentu supaya murid kelas lain (walau satu
/// paket/mapel) tidak ikut melihatnya (lihat backend MateriController &
/// MateriDownloadController). Pembuatan materi bertipe file (pdf/video/ppt/
/// docx/gambar, upload file) hanya tersedia di aplikasi Web; dari mobile guru
/// hanya bisa membuat materi bertipe teks atau link, karena tidak ada package
/// file-picker di pubspec.yaml mobile ini.
class GuruMateriScreen extends StatefulWidget {
  const GuruMateriScreen({super.key});

  @override
  State<GuruMateriScreen> createState() => _GuruMateriScreenState();
}

class _GuruMateriScreenState extends State<GuruMateriScreen> {
  List<MateriGuru> _items = [];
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
      final res = await ApiClient.instance.dio.get('/guru/materi');
      final list = (res.data['data']['data'] as List).map((e) => MateriGuru.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Gagal memuat materi.';
        _loading = false;
      });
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

  Future<void> _hapus(MateriGuru item) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Materi'),
        content: Text('Hapus materi "${item.judul}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (konfirmasi != true) return;
    try {
      await ApiClient.instance.dio.delete('/guru/materi/${item.id}');
      setState(() => _items = _items.where((e) => e.id != item.id).toList());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus materi.')));
      }
    }
  }

  Future<void> _bukaFormTambah() async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _FormMateriSheet(),
    );
    if (berhasil == true) _load();
  }

  Future<void> _bukaFormEdit(MateriGuru item) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FormMateriSheet(materi: item),
    );
    if (berhasil == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final mapelNama = context.watch<AuthController>().user?.mapelNama;

    return Scaffold(
      appBar: const GuruAppBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambah,
        backgroundColor: const Color(0xFF0D9488),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: PageHeading(mapelNama != null ? 'Materi — $mapelNama' : 'Materi'),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _error != null
                        ? ListView(
                            children: [
                              const SizedBox(height: 80),
                              Center(child: Text(_error!, style: const TextStyle(color: Colors.grey))),
                            ],
                          )
                        : _items.isEmpty
                            ? ListView(
                                children: const [
                                  SizedBox(height: 80),
                                  Center(child: Text('Belum ada materi.', style: TextStyle(color: Colors.grey))),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(12),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (context, i) {
                                  final m = _items[i];
                                  return Card(
                                    child: ListTile(
                                      leading: Icon(_iconFor(m.tipe), color: const Color(0xFF0D9488)),
                                      title: Text(m.judul),
                                      subtitle: Text(
                                        [
                                          if (m.namaMapel != null) m.namaMapel!,
                                          if (m.kelasNama != null) m.kelasNama!,
                                          if (m.deskripsi != null && m.deskripsi!.isNotEmpty) m.deskripsi!,
                                        ].join(' · '),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: PopupMenuButton<String>(
                                        onSelected: (v) {
                                          if (v == 'edit') _bukaFormEdit(m);
                                          if (v == 'hapus') _hapus(m);
                                        },
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const GuruBottomNav(currentIndex: 3),
    );
  }
}

/// Form tambah/edit materi dalam bottom sheet. Bila [materi] diisi berarti
/// mode edit (hanya judul & deskripsi yang bisa diubah, sesuai
/// PUT /guru/materi/{id}); bila kosong berarti mode tambah
/// (POST /guru/materi, dibatasi tipe teks/link saja dari mobile).
class _FormMateriSheet extends StatefulWidget {
  const _FormMateriSheet({this.materi});

  final MateriGuru? materi;

  @override
  State<_FormMateriSheet> createState() => _FormMateriSheetState();
}

class _FormMateriSheetState extends State<_FormMateriSheet> {
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  String _tipe = 'teks';
  Penugasan? _penugasan;
  bool _saving = false;

  bool get _isEdit => widget.materi != null;

  @override
  void initState() {
    super.initState();
    final m = widget.materi;
    if (m != null) {
      _judulCtrl.text = m.judul;
      _deskripsiCtrl.text = m.deskripsi ?? '';
      _tipe = m.tipe;
    }
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    _linkCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final judul = _judulCtrl.text.trim();
    if (judul.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul wajib diisi.')));
      return;
    }
    if (!_isEdit && _penugasan == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mapel & kelas wajib dipilih.')));
      return;
    }
    if (!_isEdit && _tipe == 'link' && _linkCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link wajib diisi.')));
      return;
    }
    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await ApiClient.instance.dio.put('/guru/materi/${widget.materi!.id}', data: {
          'judul': judul,
          'deskripsi': _deskripsiCtrl.text.trim(),
        });
      } else {
        await ApiClient.instance.dio.post('/guru/materi', data: {
          'penugasan_id': _penugasan!.id,
          'judul': judul,
          'tipe': _tipe,
          if (_tipe == 'link') 'link': _linkCtrl.text.trim(),
          'deskripsi': _deskripsiCtrl.text.trim(),
        });
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? 'Gagal menyimpan perubahan.' : 'Gagal menambah materi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_isEdit ? 'Edit Materi' : 'Tambah Materi', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            if (!_isEdit) ...[
              PenugasanField(onChanged: (p) => setState(() => _penugasan = p)),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            if (!_isEdit) ...[
              DropdownButtonFormField<String>(
                value: _tipe,
                decoration: const InputDecoration(labelText: 'Tipe', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'teks', child: Text('Teks')),
                  DropdownMenuItem(value: 'link', child: Text('Link')),
                ],
                onChanged: (v) => setState(() => _tipe = v ?? 'teks'),
              ),
              const SizedBox(height: 4),
              const Text(
                'Materi bertipe file (PDF/video/PPT/dokumen/gambar) hanya bisa '
                'diunggah lewat aplikasi Web.',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              if (_tipe == 'link')
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _linkCtrl,
                    decoration: const InputDecoration(labelText: 'Link', border: OutlineInputBorder()),
                    keyboardType: TextInputType.url,
                  ),
                ),
            ],
            TextField(
              controller: _deskripsiCtrl,
              decoration: InputDecoration(
                labelText: !_isEdit && _tipe == 'teks' ? 'Isi Materi' : 'Deskripsi',
                border: const OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, false),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _simpan,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
