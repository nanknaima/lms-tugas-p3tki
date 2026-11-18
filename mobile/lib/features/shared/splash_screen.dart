import 'package:flutter/material.dart';

/// Splash screen — ditampilkan minimal ~1.4 detik saat aplikasi dibuka
/// (durasi minimum diatur oleh _LmsAppState di app.dart, bukan di sini).
/// Layar ini murni tampilan; navigasi selanjutnya ditentukan oleh redirect
/// GoRouter begitu status auth & durasi minimum splash sudah terpenuhi.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D9488),
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.scale(
                scale: 0.7 + (0.3 * value),
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Center(
                  child: Text(
                    'PPI',
                    style: TextStyle(color: Color(0xFF0D9488), fontWeight: FontWeight.bold, fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'LMS Sekolah Kesetaraan',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'PKBM PPI Taiwan',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
