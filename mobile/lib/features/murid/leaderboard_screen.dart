import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../models/leaderboard.dart';
import '../../widgets/murid_app_bar.dart';
import '../auth/auth_controller.dart';

/// Papan peringkat kuis di kelas murid sendiri — poin dari akumulasi skor
/// kuis (lihat backend LeaderboardController & versi web
/// web/src/app/murid/leaderboard/page.tsx, tampilan disamakan).
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  Leaderboard? _data;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final res = await ApiClient.instance.dio.get('/murid/leaderboard');
      setState(() => _data = Leaderboard.fromJson(res.data['data']));
    } catch (_) {
      setState(() => _error = 'Belum terdaftar di kelas manapun, atau gagal memuat papan peringkat.');
    }
  }

  static const _warnaMedali = {1: Color(0xFFFBBF24), 2: Color(0xFFCBD5E1), 3: Color(0xFFFB923C)};

  @override
  Widget build(BuildContext context) {
    final muridId = context.read<AuthController>().user?.id;
    final data = _data;

    return Scaffold(
      appBar: const MuridAppBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Papan Peringkat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 2),
            const Text(
              'Peringkat kuis di kelasmu, dihitung dari akumulasi poin kuis.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
              ),
            if (data != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF731B24), Color(0xFF5F151D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                            child: const Icon(Icons.emoji_events_outlined, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Poin Kamu', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              Text('${data.poinSaya} pts', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 36, color: Colors.white24),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Peringkatmu', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              Text(
                                data.peringkatSaya != null ? '#${data.peringkatSaya} /${data.totalMurid}' : '-',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                            child: const Icon(Icons.military_tech_outlined, color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text('Top 10 Kelas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
                ),
                clipBehavior: Clip.antiAlias,
                child: data.top.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Belum ada data murid di kelas ini.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      )
                    : Column(
                        children: data.top.map((m) {
                          final sayaSendiri = m.muridId == muridId;
                          return Container(
                            color: sayaSendiri ? const Color(0xFFF1DFE1).withValues(alpha: 0.4) : null,
                            child: ListTile(
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: _warnaMedali[m.peringkat] ?? Colors.grey.shade300,
                                backgroundImage: m.avatarUrl != null ? NetworkImage(m.avatarUrl!) : null,
                                child: m.avatarUrl == null
                                    ? Text('${m.peringkat}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))
                                    : null,
                              ),
                              title: Text(
                                m.nama,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                              subtitle: sayaSendiri ? const Text('Kamu', style: TextStyle(fontSize: 11, color: Color(0xFF731B24))) : null,
                              trailing: Text('${m.poin} pts', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF731B24))),
                            ),
                          );
                        }).toList(),
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
