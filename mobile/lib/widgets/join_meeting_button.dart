import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/api_client.dart';
import '../models/pertemuan_online.dart';

/// Tombol "Join Meeting" — untuk murid, link asli baru diambil dari backend
/// saat ditekan (GET /pertemuan-online/{id}/join), bukan dikirim di payload list,
/// supaya validasi "murid terdaftar di kelas" + window waktu tetap ditegakkan server-side.
class JoinMeetingButton extends StatefulWidget {
  const JoinMeetingButton({super.key, required this.pertemuan, this.isMurid = true});

  final PertemuanOnline pertemuan;
  final bool isMurid;

  @override
  State<JoinMeetingButton> createState() => _JoinMeetingButtonState();
}

class _JoinMeetingButtonState extends State<JoinMeetingButton> {
  bool _loading = false;

  Future<void> _join() async {
    setState(() => _loading = true);
    try {
      String link = widget.pertemuan.linkMeeting;
      if (widget.isMurid) {
        final res = await ApiClient.instance.dio.get('/pertemuan-online/${widget.pertemuan.id}/join');
        link = res.data['data']['link_meeting'];
      }
      final uri = Uri.parse(link);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Tampilkan alasan asli dari backend (mis. "Pertemuan ini sudah selesai.") — sama seperti web.
      var pesan = 'Belum bisa join — cek kembali jadwal pertemuan.';
      if (e is DioException && e.response?.data is Map && e.response?.data['message'] is String) {
        pesan = e.response?.data['message'];
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.pertemuan.joinAktif;
    return ElevatedButton(
      onPressed: active && !_loading ? _join : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF731B24),
        disabledBackgroundColor: Colors.grey.shade300,
      ),
      child: _loading
          ? const SizedBox(height: 14, width: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
          : Text(active ? 'Join Meeting' : (widget.pertemuan.sudahSelesai ? 'Sudah Selesai' : 'Belum Aktif'), style: TextStyle(color: active ? Colors.white : Colors.grey.shade600)),
    );
  }
}
