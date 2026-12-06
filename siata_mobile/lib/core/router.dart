import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/about/about_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/auth/teller_screen.dart';
import '../features/backup/backup_screen.dart';
import '../features/bank/bank_screen.dart';
import '../features/cetak/master_buku_screen.dart';
import '../features/cetak/print_buku_screen.dart';
import '../features/cetak/setting_print_screen.dart';
import '../features/cetak/struk_screen.dart';
import '../features/grafik/grafik_screen.dart';
import '../features/home/exit_screen.dart';
import '../features/home/home_shell.dart';
import '../features/laporan/lap_pinjaman_screen.dart';
import '../features/laporan/laporan_screen.dart';
import '../features/laporan/rekap_kelas_screen.dart';
import '../features/laporan/rekap_siswa_screen.dart';
import '../features/nasabah/kelas_screen.dart';
import '../features/nasabah/nasabah_form.dart';
import '../features/nasabah/nasabah_screen.dart';
import '../features/neraca/neraca_screen.dart';
import '../features/pengaturan/pengaturan_screen.dart';
import '../features/pengaturan/tema_screen.dart';
import '../features/pinjaman/bayar_screen.dart';
import '../features/pinjaman/peminjam_form.dart';
import '../features/pinjaman/peminjam_list_screen.dart';
import '../features/pinjaman/pinjaman_screen.dart';
import '../features/tabungan/transaksi_screen.dart';
import 'session.dart';

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<SessionState>(sessionProvider, (SessionState? _, SessionState _) {
    refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;
      if (session.username == null) {
        return loc == '/login' ? null : '/login';
      }
      if (session.teller == null) {
        return loc == '/teller' ? null : '/teller';
      }
      if (loc == '/login') return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        builder: (BuildContext c, GoRouterState s) => const LoginScreen(),
      ),
      GoRoute(
        path: '/teller',
        builder: (BuildContext c, GoRouterState s) => const TellerScreen(),
      ),
      GoRoute(
        path: '/splash',
        builder: (BuildContext c, GoRouterState s) => const SplashScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (BuildContext c, GoRouterState s) => const HomeShell(),
      ),
      GoRoute(
        path: '/nasabah',
        builder: (BuildContext c, GoRouterState s) => const NasabahScreen(),
      ),
      GoRoute(
        path: '/nasabah/form',
        builder: (BuildContext c, GoRouterState s) => const NasabahFormScreen(),
      ),
      GoRoute(
        path: '/kelas',
        builder: (BuildContext c, GoRouterState s) => const KelasScreen(),
      ),
      GoRoute(
        path: '/tabungan',
        builder: (BuildContext c, GoRouterState s) => const TransaksiScreen(),
      ),
      GoRoute(
        path: '/bank',
        builder: (BuildContext c, GoRouterState s) => const BankScreen(),
      ),
      GoRoute(
        path: '/neraca',
        builder: (BuildContext c, GoRouterState s) => const NeracaScreen(),
      ),
      GoRoute(
        path: '/grafik',
        builder: (BuildContext c, GoRouterState s) => const GrafikScreen(),
      ),
      GoRoute(
        path: '/peminjam',
        builder: (BuildContext c, GoRouterState s) =>
            const PeminjamListScreen(),
      ),
      GoRoute(
        path: '/peminjam/form',
        builder: (BuildContext c, GoRouterState s) =>
            const PeminjamFormScreen(),
      ),
      GoRoute(
        path: '/pinjaman',
        builder: (BuildContext c, GoRouterState s) => const PinjamanScreen(),
      ),
      GoRoute(
        path: '/bayar',
        builder: (BuildContext c, GoRouterState s) => const BayarScreen(),
      ),
      GoRoute(
        path: '/laporan/harian',
        builder: (BuildContext c, GoRouterState s) =>
            const LaporanScreen(jenis: LaporanJenis.harian),
      ),
      GoRoute(
        path: '/laporan/bank',
        builder: (BuildContext c, GoRouterState s) =>
            const LaporanScreen(jenis: LaporanJenis.bank),
      ),
      GoRoute(
        path: '/laporan/bayar',
        builder: (BuildContext c, GoRouterState s) =>
            const LaporanScreen(jenis: LaporanJenis.bayar),
      ),
      GoRoute(
        path: '/laporan/siswa',
        builder: (BuildContext c, GoRouterState s) => const RekapSiswaScreen(),
      ),
      GoRoute(
        path: '/laporan/kelas',
        builder: (BuildContext c, GoRouterState s) => const RekapKelasScreen(),
      ),
      GoRoute(
        path: '/laporan/pinjaman',
        builder: (BuildContext c, GoRouterState s) => const LapPinjamanScreen(),
      ),
      GoRoute(
        path: '/cetak/buku',
        builder: (BuildContext c, GoRouterState s) => PrintBukuScreen(
          initialNomor: int.tryParse(s.uri.queryParameters['nomor'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/cetak/master',
        builder: (BuildContext c, GoRouterState s) => const MasterBukuScreen(),
      ),
      GoRoute(
        path: '/cetak/struk',
        builder: (BuildContext c, GoRouterState s) => StrukScreen(
          initialNomor: int.tryParse(s.uri.queryParameters['nomor'] ?? ''),
          initialUrut: s.uri.queryParameters['urut'],
        ),
      ),
      GoRoute(
        path: '/setting-print',
        builder: (BuildContext c, GoRouterState s) =>
            const SettingPrintScreen(),
      ),
      GoRoute(
        path: '/backup',
        builder: (BuildContext c, GoRouterState s) => const BackupScreen(),
      ),
      GoRoute(
        path: '/exit',
        builder: (BuildContext c, GoRouterState s) => const ExitScreen(),
      ),
      GoRoute(
        path: '/pengaturan',
        builder: (BuildContext c, GoRouterState s) => const PengaturanScreen(),
      ),
      GoRoute(
        path: '/tema',
        builder: (BuildContext c, GoRouterState s) => const TemaScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (BuildContext c, GoRouterState s) => const AboutScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
