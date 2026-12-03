import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:siata_mobile/app.dart';

void main() {
  testWidgets('App builds and displays SIATA', (WidgetTester tester) async {
    await initializeDateFormatting('id_ID');
    await tester.pumpWidget(const ProviderScope(child: SiataApp()));
    await tester.pumpAndSettle();

    expect(find.text('SIATA'), findsOneWidget);
  });
}
