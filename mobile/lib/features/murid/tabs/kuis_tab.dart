import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api_client.dart';
import '../../../models/kuis.dart';

/// Tab "Kuis" di halaman detail mapel — daftar kuis dengan status buka/tutup
/// berdasarkan jadwal mulai & selesai.
class KuisTab extends StatefulWidget {
  const KuisTab({super.key, this.mapelId});

  /// null = semua mapel (halaman /murid/kuis dari dashboard).
  final int? mapelId;

  @override
  State<KuisTab> createState() => _KuisTabState();
}

class _KuisTabState extends State<KuisTab> {
  List<Kuis> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get('/murid/kuis', queryParameters: {if (widget.mapelId != null) 'mapel_id': widget.mapelId});
      final list = (res.data['data'] as List).map((e) => Kuis.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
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
            Center(child: Text('Belum ada kuis.', style: TextStyle(color: Colors.grey))),
          ],
        ),
      );
    }
    final now = DateTime.now();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final k = _items[i];
          final belumMulai = now.isBefore(k.mulaiDate);
          final sudahSelesai = now.isAfter(k.selesaiDate);
          final buka = !belumMulai && !sudahSelesai;
          final statusLabel = belumMulai ? 'Belum dibuka' : (sudahSelesai ? 'Sudah berakhir' : 'Sedang berlangsung');
          final statusColor = belumMulai ? Colors.grey : (sudahSelesai ? Colors.redAccent : const Color(0xFF0D9488));
          return Card(
            child: ListTile(
              leading: const Icon(Icons.quiz_outlined, color: Color(0xFF0D9488)),
              title: Text(k.judul),
              subtitle: Text('${k.totalSoal} soal · ${k.durasiMenit} menit'),
              trailing: Chip(
                label: Text(statusLabel, style: const TextStyle(fontSize: 11, color: Colors.white)),
                backgroundColor: statusColor,
                padding: EdgeInsets.zero,
              ),
              onTap: buka ? () => context.push('/murid/kuis/${k.id}') : null,
            ),
          );
        },
      ),
    );
  }
}
