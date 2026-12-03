import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/login_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/auth/teller_screen.dart';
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
        builder: (BuildContext c, GoRouterState s) =>
            const Scaffold(body: Center(child: Text('HOME'))),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
