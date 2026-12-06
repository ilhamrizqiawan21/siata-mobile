import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/db/app_database.dart';
import 'package:siata_mobile/core/theme/app_theme.dart';
import 'package:siata_mobile/features/nasabah/kelas_screen.dart';
import 'package:siata_mobile/features/nasabah/nasabah_screen.dart';

Future<AppDatabase> _pumpPage(WidgetTester tester, Widget page) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase.memory();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(theme: buildAppTheme(null), home: page),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  return db;
}

void main() {
  testWidgets('NasabahScreen CRUD: tambah, edit, hapus', (tester) async {
    await _pumpPage(tester, const NasabahScreen());
    expect(find.text('Jumlah Nasabah 0'), findsOneWidget);

    // Tambah
    await tester.tap(find.text('Tambah'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextField).at(1), 'Budi');
    await tester.enterText(find.byType(TextField).at(2), 'Jl. Merdeka');
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Data berhasil disimpan!'), findsOneWidget);
    await tester.tap(find.text('OK').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('Jumlah Nasabah 1'), findsOneWidget);

    // Select row and Edit
    await tester.tap(find.text('Budi'));
    await tester.pump();
    await tester.tap(find.text('Edit'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextField).at(1), 'Budi Santoso');
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('EDIT Data berhasil disimpan!'), findsOneWidget);
    await tester.tap(find.text('OK').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Budi Santoso'), findsOneWidget);

    // Select row and Hapus
    await tester.tap(find.text('Budi Santoso'));
    await tester.pump();
    await tester.tap(find.text('Hapus'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.textContaining('Semua data Setoran Tabungan dari Budi Santoso'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ya'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('tidak bisa dikembalikan!'), findsOneWidget);
    await tester.tap(find.text('Ya'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Budi Santoso telah dihapus permanen!'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Jumlah Nasabah 0'), findsOneWidget);
  });

  testWidgets('KelasScreen CRUD: tambah & hapus', (tester) async {
    await _pumpPage(tester, const KelasScreen());
    expect(find.text('XII'), findsOneWidget);

    await tester.tap(find.text('Tambah'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'TK');
    await tester.tap(find.text('OK'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('TK'), findsOneWidget);

    await tester.tap(find.text('TK'));
    await tester.pump();
    await tester.tap(find.text('Hapus'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Yakin hapus data kelas TK ?'), findsOneWidget);
    await tester.tap(find.text('Ya'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('TK'), findsNothing);
  });

  testWidgets('Kelas editor disposes safely on Cancel and Escape', (
    tester,
  ) async {
    await _pumpPage(tester, const KelasScreen());

    await tester.tap(find.text('Tambah'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Kelas'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Tambah'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Tambah Kelas'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Search dialog disposes safely on Cancel and Escape', (
    tester,
  ) async {
    await _pumpPage(tester, const NasabahScreen());

    await tester.tap(find.text('Cari'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Pencarian'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Cari'));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Pencarian'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
