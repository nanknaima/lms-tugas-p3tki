import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../models/kelas_guru.dart';

/// Dialog "Kelas Lainnya" — dipakai di semua form yang punya pilihan Kelas
/// (Materi, Kuis, Tugas, Pertemuan Online). Daftar kelas default hanya berisi
/// kelas yang paket-nya sama dengan mapel yang diampu guru (lihat GET
/// /guru/kelas); dialog ini membuat kelas BARU (POST /guru/kelas) untuk kasus
/// kelas yang dibutuhkan belum ada di daftar itu, mengikuti struktur
/// kesetaraan: Paket A tingkat 1-6, Paket B & C tingkat 1-3.
Future<KelasGuru?> showTambahKelasDialog(BuildContext context) {
  return showDialog<KelasGuru>(
    context: context,
    builder: (dialogContext) => const _TambahKelasDialog(),
  );
}

class _TambahKelasDialog extends StatefulWidget {
  const _TambahKelasDialog();

  @override
  State<_TambahKelasDialog> createState() => _TambahKelasDialogState();
}

class _TambahKelasDialogState extends State<_TambahKelasDialog> {
  String _paket = 'A';
  final _tingkatCtrl = TextEditingController(text: '1');
  final _namaCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  static const _rentangTingkat = {'A': '1–6', 'B': '1–3', 'C': '1–3'};

  @override
  void dispose() {
    _tingkatCtrl.dispose();
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final tingkat = _tingkatCtrl.text.trim();
    if (tingkat.isEmpty) {
      setState(() => _error = 'Tingkat wajib diisi.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final res = await ApiClient.instance.dio.post('/guru/kelas', data: {
        'paket': _paket,
        'tingkat': tingkat,
        if (_namaCtrl.text.trim().isNotEmpty) 'nama_kelas': _namaCtrl.text.trim(),
      });
      final kelas = KelasGuru.fromJson({...res.data['data'], 'murid': []});
      if (mounted) Navigator.of(context).pop(kelas);
    } catch (_) {
      setState(() {
        _saving = false;
        _error = 'Gagal menambah kelas.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kelas Lainnya'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contoh: Kelas 1-3 Paket C, Kelas 1-3 Paket B, Kelas 1-6 Paket A.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _paket,
              decoration: const InputDecoration(labelText: 'Paket', border: OutlineInputBorder(), isDense: true),
              items: const [
                DropdownMenuItem(value: 'A', child: Text('Paket A')),
                DropdownMenuItem(value: 'B', child: Text('Paket B')),
                DropdownMenuItem(value: 'C', child: Text('Paket C')),
              ],
              onChanged: (v) => setState(() => _paket = v ?? 'A'),
            ),
            const SizedBox(height: 4),
            Text('Tingkat berlaku ${_rentangTingkat[_paket]}', style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
            const SizedBox(height: 10),
            TextField(
              controller: _tingkatCtrl,
              decoration: const InputDecoration(labelText: 'Tingkat', border: OutlineInputBorder(), isDense: true),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Kelas (opsional)',
                border: OutlineInputBorder(),
                isDense: true,
                hintText: 'Kosongkan utk otomatis: "Paket X - Kelas Y"',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(), child: const Text('Batal')),
        FilledButton(
          onPressed: _saving ? null : _simpan,
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
          child: _saving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Tambah'),
        ),
      ],
    );
  }
}
