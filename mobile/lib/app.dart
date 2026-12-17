import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/locale_controller.dart';
import 'core/theme_controller.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/guru/absensi_screen.dart';
import 'features/guru/chats_screen.dart';
import 'features/guru/dashboard_screen.dart';
import 'features/guru/kuis_detail_screen.dart';
import 'features/guru/kuis_screen.dart';
import 'features/guru/materi_screen.dart';
import 'features/guru/nilai_akhir_screen.dart';
import 'features/guru/pertemuan_online_screen.dart';
import 'features/guru/profil_screen.dart';
import 'features/guru/tugas_detail_screen.dart';
import 'features/guru/tugas_screen.dart';
import 'widgets/guru_app_bar.dart';
import 'widgets/guru_bottom_nav.dart';
import 'features/murid/absensi_screen.dart';
import 'features/murid/chats_screen.dart';
import 'features/murid/dashboard_screen.dart';
import 'features/murid/bantuan_screen.dart';
import 'features/murid/kartu_siswa_screen.dart';
import 'features/murid/kelola_profil_screen.dart';
import 'features/murid/kuis_kerjakan_screen.dart';
import 'features/murid/tugas_detail_screen.dart';
import 'features/murid/tabs/tugas_tab.dart';
import 'features/murid/tabs/kuis_tab.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/murid_app_bar.dart';
import 'features/murid/leaderboard_screen.dart';
import 'features/murid/mapel_detail_screen.dart';
import 'features/murid/mapel_list_screen.dart';
import 'features/murid/media_library_screen.dart';
import 'features/murid/nilai_akhir_screen.dart';
import 'features/murid/pengaturan_screen.dart';
import 'features/murid/profil_screen.dart';
import 'features/murid/progres_belajar_screen.dart';
import 'features/murid/tagihan_screen.dart';
import 'features/murid/wisuda_screen.dart';
import 'features/shared/notifikasi_screen.dart';
import 'features/shared/pengumuman_detail_screen.dart';
import 'features/shared/splash_screen.dart';
import 'models/mapel.dart';

/// Root widget: menyediakan AuthController + GoRouter dengan redirect
/// berbasis role (mirip middleware `role:` di backend & useAuth() di web).
///
/// StatefulWidget (bukan Stateless) karena kita perlu menahan splash screen
/// tampil minimal ~1.4 detik lewat [_splashMinElapsed], lalu meng-trigger
/// rebuild (dan dengan itu redirect GoRouter dievaluasi ulang) via setState.
class LmsApp extends StatefulWidget {
  const LmsApp({super.key});

  @override
  State<LmsApp> createState() => _LmsAppState();
}

class _LmsAppState extends State<LmsApp> {
  bool _splashMinElapsed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _splashMinElapsed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()..bootstrap()),
        ChangeNotifierProvider(create: (_) => ThemeController()..load()),
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
      ],
      child: Consumer2<AuthController, ThemeController>(
        builder: (context, auth, themeController, _) {
          final router = _buildRouter(auth);
          return MaterialApp.router(
            title: 'LMS Sekolah Kesetaraan',
            debugShowCheckedModeBanner: false,
            // Warna utama maroon PUSTARA (#731B24), sama dengan web.
            // Varian "fidelity" menjaga warna utama tetap dekat dengan
            // maroon aslinya, tidak bergeser jadi merah pucat.
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF731B24),
                brightness: Brightness.light,
                dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF731B24),
                brightness: Brightness.dark,
                dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
              ),
              useMaterial3: true,
            ),
            // Mode gelap belum didukung: banyak layar masih memakai latar
            // terang yang ditulis langsung (Colors.white, dll.), sehingga teks
            // bawaan mode gelap jadi pucat dan tidak terbaca. Sementara itu
            // aplikasi dikunci ke tema terang sampai semua layar siap.
            themeMode: ThemeMode.light,
            routerConfig: router,
          );
        },
      ),
    );
  }

  // Dibangun ulang setiap build() (dipicu setState di sini ATAU notifyListeners
  // di AuthController lewat refreshListenable) — pola yang sudah ada sebelumnya
  // untuk menangani transisi auth.loading, sekarang juga menangani splash.
  GoRouter _buildRouter(AuthController auth) {
    return GoRouter(
      refreshListenable: auth,
      initialLocation: '/splash',
      redirect: (context, state) {
        final onSplash = state.matchedLocation == '/splash';
        if (!_splashMinElapsed || auth.loading) {
          return onSplash ? null : '/splash';
        }

        final loggedIn = auth.isLoggedIn;
        final loggingIn = state.matchedLocation == '/login';

        if (!loggedIn) return loggingIn ? null : '/login';
        final isGuru = auth.user!.isGuru;
        final beranda = isGuru ? '/guru/dashboard' : '/murid/dashboard';
        if (loggingIn || onSplash) return beranda;

        // Penjaga peran: guru tidak boleh masuk ke layar murid, dan sebaliknya.
        // Tanpa ini, guru yang membuka Notifikasi lalu menekan Home/Profil
        // ikut berpindah ke tampilan murid (Tagihan, Kartu Siswa, Wisuda).
        final loc = state.matchedLocation;
        if (isGuru && loc.startsWith('/murid')) return '/guru/dashboard';
        if (!isGuru && loc.startsWith('/guru')) return '/murid/dashboard';
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
        GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

        // ── Guru ─────────────────────────────────────────────
        GoRoute(path: '/guru/dashboard', builder: (context, state) => const GuruDashboardScreen()),
        GoRoute(path: '/guru/materi', builder: (context, state) => const GuruMateriScreen()),
        GoRoute(path: '/guru/tugas', builder: (context, state) => const GuruTugasScreen()),
        GoRoute(
          path: '/guru/tugas/:id',
          builder: (context, state) => GuruTugasDetailScreen(tugasId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/guru/absensi', builder: (context, state) => const GuruAbsensiScreen()),
        GoRoute(
          path: '/guru/pertemuan-online',
          builder: (context, state) => const GuruPertemuanOnlineScreen(),
        ),
        GoRoute(path: '/guru/kuis', builder: (context, state) => const GuruKuisScreen()),
        GoRoute(
          path: '/guru/kuis/:id',
          builder: (context, state) => GuruKuisDetailScreen(kuisId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/guru/nilai-akhir', builder: (context, state) => const GuruNilaiAkhirScreen()),
        GoRoute(path: '/guru/chats', builder: (context, state) => const GuruChatsScreen()),
        GoRoute(path: '/guru/profil', builder: (context, state) => const GuruProfilScreen()),
        GoRoute(
          path: '/guru/kelola-profil',
          builder: (context, state) => const KelolaProfilScreen(
            appBar: GuruAppBar(),
            bottomNavigationBar: GuruBottomNav(currentIndex: 3),
          ),
        ),
        GoRoute(
          path: '/guru/media-library',
          builder: (context, state) => const MediaLibraryScreen(
            appBar: GuruAppBar(),
            bottomNavigationBar: GuruBottomNav(currentIndex: 3),
          ),
        ),
        GoRoute(
          path: '/guru/pengaturan',
          builder: (context, state) => const PengaturanScreen(
            appBar: GuruAppBar(),
            bottomNavigationBar: GuruBottomNav(currentIndex: 3),
          ),
        ),
        GoRoute(
          path: '/guru/bantuan',
          builder: (context, state) => const BantuanScreen(
            appBar: GuruAppBar(),
            bottomNavigationBar: GuruBottomNav(currentIndex: 3),
          ),
        ),

        // ── Murid ────────────────────────────────────────────
        GoRoute(path: '/murid/dashboard', builder: (context, state) => const MuridDashboardScreen()),
        GoRoute(
          path: '/murid/tugas',
          builder: (context, state) => const Scaffold(
            appBar: MuridAppBar(),
            body: Column(children: [
              Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: PageHeading('Tugas Saya')),
              Expanded(child: TugasTab()),
            ]),
            bottomNavigationBar: AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
          ),
        ),
        GoRoute(
          path: '/murid/tugas/:id',
          builder: (context, state) => MuridTugasDetailScreen(tugasId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/murid/materi', builder: (context, state) => const MapelListScreen()),
        GoRoute(
          path: '/murid/materi/:id',
          builder: (context, state) => MapelDetailScreen(
            mapelId: int.parse(state.pathParameters['id']!),
            mapel: state.extra as Mapel?,
          ),
        ),
        GoRoute(
          path: '/murid/kuis',
          builder: (context, state) => const Scaffold(
            appBar: MuridAppBar(),
            body: Column(children: [
              Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 0), child: PageHeading('Kuis')),
              Expanded(child: KuisTab()),
            ]),
            bottomNavigationBar: AppBottomNav(currentIndex: AppBottomNav.tanpaTab),
          ),
        ),
        GoRoute(
          path: '/murid/kuis/:id',
          builder: (context, state) => KuisKerjakanScreen(kuisId: int.parse(state.pathParameters['id']!)),
        ),
        GoRoute(path: '/murid/profil', builder: (context, state) => const ProfilScreen()),
        GoRoute(path: '/murid/chats', builder: (context, state) => const ChatsScreen()),
        GoRoute(path: '/murid/absensi', builder: (context, state) => const AbsensiScreen()),
        GoRoute(path: '/murid/nilai-akhir', builder: (context, state) => const NilaiAkhirScreen()),
        GoRoute(path: '/murid/leaderboard', builder: (context, state) => const LeaderboardScreen()),
        GoRoute(path: '/murid/tagihan', builder: (context, state) => const TagihanScreen()),
        GoRoute(path: '/murid/kartu-siswa', builder: (context, state) => const KartuSiswaScreen()),
        GoRoute(path: '/murid/progres-belajar', builder: (context, state) => const ProgresBelajarScreen()),
        GoRoute(path: '/murid/wisuda', builder: (context, state) => const WisudaScreen()),
        GoRoute(path: '/murid/kelola-profil', builder: (context, state) => const KelolaProfilScreen()),
        GoRoute(path: '/murid/media-library', builder: (context, state) => const MediaLibraryScreen()),
        GoRoute(path: '/murid/pengaturan', builder: (context, state) => const PengaturanScreen()),
        GoRoute(path: '/murid/bantuan', builder: (context, state) => const BantuanScreen()),

        // ── Shared ───────────────────────────────────────────
        GoRoute(path: '/notifikasi', builder: (context, state) => const NotifikasiScreen()),
        GoRoute(
          path: '/pengumuman/:id',
          builder: (context, state) => PengumumanDetailScreen(id: state.pathParameters['id']!),
        ),
      ],
    );
  }
}
