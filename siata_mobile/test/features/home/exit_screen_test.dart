import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/home/exit_screen.dart';

void main() {
  testWidgets('ExitScreen displays 3 exact options and handles actions', (
    WidgetTester tester,
  ) async {
    var exited = false;
    final router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (BuildContext context, GoRouterState _) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => context.push('/exit'),
                child: const Text('Open Exit'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/exit',
          builder: (BuildContext _, GoRouterState _) => ExitScreen(
            onExit: () async {
              exited = true;
            },
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: buildAppTheme(null),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Exit'));
    await tester.pumpAndSettle();

    expect(find.text('Apa yang akan anda lakukan?'), findsOneWidget);
    expect(find.text('Keluar dan backup database'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
    expect(find.text('Kembali ke Siata'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(exited, isTrue);

    await tester.tap(find.text('Kembali ke Siata'));
    await tester.pumpAndSettle();
    expect(find.text('Open Exit'), findsOneWidget);
  });
}
