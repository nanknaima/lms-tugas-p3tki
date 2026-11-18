import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api_client.dart';
import '../../../models/absensi.dart';
import '../../../models/mapel.dart';
import '../../../models/tugas.dart';

/// Tab "Info" di halaman detail mapel — info kelas (kode/paket/pengajar)
/// ditambah dua kartu data langsung: ringkasan presensi & tugas yang belum
/// dikumpulkan pada mapel ini.
class InfoTab extends StatefulWidget {
  const InfoTab({super.key, required this.mapelId, required this.mapel});

  final int mapelId;
  final Mapel? mapel;

  @override
  State<InfoTab> createState() => _InfoTabState();
}

class _InfoTabState extends State<InfoTab> {
  List<AbsensiMurid> _absensi = [];
  List<TugasRingkas> _tugas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resA = await ApiClient.instance.dio.get(
        '/murid/absensi',
        queryParameters: {'mapel_id': widget.mapelId},
      );
      final resT = await ApiClient.instance.dio.get(
        '/murid/tugas',
        queryParameters: {'mapel_id': widget.mapelId},
      );
      setState(() {
        _absensi = (resA.data['data'] as List).map((e) => AbsensiMurid.fromJson(e)).toList();
        _tugas = (resT.data['data'] as List).map((e) => TugasRingkas.fromJson(e)).toList();
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mapel = widget.mapel;
    final hadir = _absensi.where((a) => a.status == 'hadir').length;
    final totalAbsensi = _absensi.length;
    final belumDikumpulkan =
        _tugas.where((t) => t.status == 'belum' || t.status == 'terlambat').take(3).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Info Kelas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('Kode: ${mapel?.kode ?? '-'}'),
                  const SizedBox(height: 4),
                  Text('Paket: ${mapel?.paket ?? '-'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pengajar', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('Nama: ${mapel?.guru?.user.nama ?? 'Belum ditentukan'}'),
                  if (mapel?.guru?.noHp != null) ...[
                    const SizedBox(height: 4),
                    Text('No. HP: ${mapel!.guru!.noHp}'),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.event_available_outlined, size: 18, color: Color(0xFF0D9488)),
                      SizedBox(width: 6),
                      Text('Presensi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _loading
                      ? const Text('Memuat...', style: TextStyle(color: Colors.grey, fontSize: 12))
                      : Text('Hadir: $hadir/$totalAbsensi'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.assignment_late_outlined, size: 18, color: Color(0xFF0D9488)),
                      SizedBox(width: 6),
                      Text('Tugas Belum Dikumpulkan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_loading)
                    const Text('Memuat...', style: TextStyle(color: Colors.grey, fontSize: 12))
                  else if (belumDikumpulkan.isEmpty)
                    const Text(
                      'Semua tugas sudah dikumpulkan 🎉',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    )
                  else
                    ...belumDikumpulkan.map((t) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(t.judul, style: const TextStyle(fontSize: 13)),
                          subtitle: Text('Deadline: ${t.deadline}', style: const TextStyle(fontSize: 11)),
                          trailing: const Icon(Icons.chevron_right, size: 18),
                          onTap: () => context.push('/murid/tugas/${t.id}'),
                        )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
