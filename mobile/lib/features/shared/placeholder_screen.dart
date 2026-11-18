import 'package:flutter/material.dart';

/// Layar sementara untuk route yang strukturnya sudah didefinisikan di GoRouter
/// tapi UI detailnya belum diimplementasikan di scaffold ini (Materi, Kuis,
/// Absensi guru, dsb.) — ikuti pola MuridDashboardScreen/GuruDashboardScreen
/// (ApiClient.instance.dio.get(...) lalu render list) untuk melengkapinya.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Halaman "$title" — endpoint API sudah tersedia di backend,\n'
            'tinggal diimplementasikan mengikuti pola dashboard yang sudah jadi.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
