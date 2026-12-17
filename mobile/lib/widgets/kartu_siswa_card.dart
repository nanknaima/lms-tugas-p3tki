import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/user.dart';

const _maroonPdf = PdfColor.fromInt(0xFF731B24);

/// Kartu identitas murid ala kartu pelajar — nama, NIS, kelas, paket + tombol
/// cetak PDF. Dipakai di halaman Profil dan di grid "Kelasku" (tile Kartu Siswa).
///
/// "Cetak" membuat dokumen PDF sungguhan (paket `pdf` + `printing`) lalu
/// membuka dialog print/share bawaan OS — bukan lagi sekadar screenshot.
/// Rapor sengaja TIDAK dicetak dari sini karena rapor resmi berbentuk fisik
/// dari sekolah, bukan dokumen digital.
class KartuSiswaCard extends StatefulWidget {
  const KartuSiswaCard({super.key, required this.user});

  final AppUser user;

  @override
  State<KartuSiswaCard> createState() => _KartuSiswaCardState();
}

class _KartuSiswaCardState extends State<KartuSiswaCard> {
  bool _mencetak = false;

  Future<void> _cetakKartuSiswa() async {
    setState(() => _mencetak = true);
    try {
      final user = widget.user;
      pw.MemoryImage? foto;
      if (user.avatarUrl != null) {
        try {
          final res = await Dio().get<List<int>>(
            user.avatarUrl!,
            options: Options(responseType: ResponseType.bytes),
          );
          foto = pw.MemoryImage(Uint8List.fromList(res.data!));
        } catch (_) {
          // Gagal ambil foto (mis. offline) — lanjut tanpa foto, tampilkan inisial saja.
        }
      }

      final doc = pw.Document();
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a6,
          margin: const pw.EdgeInsets.all(20),
          build: (context) {
            return pw.Container(
              padding: const pw.EdgeInsets.all(16),
              decoration: pw.BoxDecoration(
                color: _maroonPdf,
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'KARTU STUDI',
                    style: pw.TextStyle(color: PdfColors.white, fontSize: 10, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(height: 12),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Container(
                        width: 48,
                        height: 48,
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          shape: pw.BoxShape.circle,
                          image: foto != null ? pw.DecorationImage(image: foto, fit: pw.BoxFit.cover) : null,
                        ),
                        alignment: pw.Alignment.center,
                        child: foto == null
                            ? pw.Text(
                                user.nama.isNotEmpty ? user.nama[0].toUpperCase() : '?',
                                style: pw.TextStyle(color: _maroonPdf, fontSize: 20, fontWeight: pw.FontWeight.bold),
                              )
                            : null,
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              user.nama,
                              style: pw.TextStyle(color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold),
                            ),
                            pw.Text('NIS ${user.nis ?? "-"}', style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
                            pw.Text(
                              '${user.kelasNama ?? "Kelas belum ditentukan"}${user.paket != null ? " - Paket ${user.paket}" : ""}',
                              style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );

      await Printing.layoutPdf(onLayout: (_) => doc.save(), name: 'kartu-studi-${user.nis ?? user.id}.pdf');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyiapkan PDF kartu studi.')),
        );
      }
    } finally {
      if (mounted) setState(() => _mencetak = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF731B24), Color(0xFF5F151D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white24,
                backgroundImage: user.avatarUrl != null ? CachedNetworkImageProvider(user.avatarUrl!) : null,
                child: user.avatarUrl == null
                    ? Text(
                        user.nama.isNotEmpty ? user.nama[0].toUpperCase() : '?',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                      )
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.nama,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('NIS ${user.nis ?? "-"}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      '${user.kelasNama ?? "Kelas belum ditentukan"}${user.paket != null ? " · Paket ${user.paket}" : ""}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _mencetak ? null : _cetakKartuSiswa,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _mencetak
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.print_outlined, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _mencetak ? 'Menyiapkan PDF...' : 'Cetak Kartu Studi (PDF)',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
