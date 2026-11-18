import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api_client.dart';
import '../../../models/tugas.dart';

/// Tab "Tugas" di halaman detail mapel — daftar seluruh tugas mata pelajaran
/// ini beserta status pengerjaannya (belum/terlambat/dinilai/terlewat).
class TugasTab extends StatefulWidget {
  const TugasTab({super.key, this.mapelId});

  /// null = semua mapel (halaman /murid/tugas).
  final int? mapelId;

  @override
  State<TugasTab> createState() => _TugasTabState();
}

class _TugasTabState extends State<TugasTab> {
  List<TugasRingkas> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final res = await ApiClient.instance.dio.get(
        '/murid/tugas',
        queryParameters: {if (widget.mapelId != null) 'mapel_id': widget.mapelId},
      );
      final list = (res.data['data'] as List).map((e) => TugasRingkas.fromJson(e)).toList();
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'dinilai':
        return Colors.green;
      case 'terlambat':
      case 'terlewat':
        return Colors.red;
      default:
        return Colors.grey;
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
            Center(child: Text('Belum ada tugas.', style: TextStyle(color: Colors.grey))),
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
          final t = _items[i];
          final warna = _warnaStatus(t.status);
          return Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_outlined, color: Color(0xFF0D9488)),
              title: Text(t.judul),
              subtitle: Text('Deadline: ${t.deadline}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: warna.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: warna),
                ),
                child: Text(t.status, style: TextStyle(color: warna, fontSize: 11)),
              ),
              onTap: () => context.push('/murid/tugas/${t.id}'),
            ),
          );
        },
      ),
    );
  }
}
