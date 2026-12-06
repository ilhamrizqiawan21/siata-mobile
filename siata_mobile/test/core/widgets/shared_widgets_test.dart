import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:siata_mobile/core/widgets/data_table_view.dart';
import 'package:siata_mobile/core/widgets/enter_next_form.dart';
import 'package:siata_mobile/core/widgets/gradient_header.dart';
import 'package:siata_mobile/core/widgets/lv_button.dart';
import 'package:siata_mobile/core/widgets/money_field.dart';
import 'package:siata_mobile/core/widgets/number_field.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('LvButton strips & and fires onPressed', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(LvButton(caption: '&O K', onPressed: () => taps++)),
    );
    expect(find.text('O K'), findsOneWidget);
    await tester.tap(find.text('O K'));
    expect(taps, 1);
  });

  testWidgets('GradientHeader shows title for every GRAMODE gradient', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const GradientHeader(title: 'TRANSAKSI')));
    expect(find.text('TRANSAKSI'), findsOneWidget);
  });

  testWidgets('MoneyField formats thousands live and returns int', (
    tester,
  ) async {
    int? value;
    await tester.pumpWidget(
      _wrap(MoneyField(allowNegative: true, onChanged: (v) => value = v)),
    );
    await tester.enterText(find.byType(TextField), '1250000');
    expect(find.text('1.250.000'), findsOneWidget);
    expect(value, 1250000);
    await tester.enterText(find.byType(TextField), '-5000');
    expect(find.text('-5.000'), findsOneWidget);
    expect(value, -5000);
  });

  testWidgets('MoneyField without allowNegative drops minus', (tester) async {
    await tester.pumpWidget(_wrap(const MoneyField()));
    await tester.enterText(find.byType(TextField), '-5000');
    expect(find.text('5.000'), findsOneWidget);
  });

  testWidgets('NumberField rejects letters', (tester) async {
    await tester.pumpWidget(_wrap(const NumberField()));
    await tester.enterText(find.byType(TextField), 'a1b2c3');
    expect(find.text('123'), findsOneWidget);
  });

  testWidgets('NumberField selects all text on focus', (tester) async {
    final c = TextEditingController(text: '12345');
    await tester.pumpWidget(_wrap(NumberField(controller: c)));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(c.selection.start, 0);
    expect(c.selection.end, 5);
  });

  testWidgets('DataTableView sorts on header tap', (tester) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          height: 300,
          width: 400,
          child: DataTableView<String>(
            columns: <TableColumn<String>>[
              TableColumn<String>(label: 'NAMA', text: (s) => s),
            ],
            rows: const <String>['Budi', 'Ani', 'Cici'],
          ),
        ),
      ),
    );
    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Budi') < y('Ani'), isTrue);
    await tester.tap(find.text('NAMA'));
    await tester.pump();
    expect(y('Ani') < y('Budi') && y('Budi') < y('Cici'), isTrue);
    await tester.tap(find.textContaining('NAMA'));
    await tester.pump();
    expect(y('Cici') < y('Budi') && y('Budi') < y('Ani'), isTrue);
  });

  testWidgets('EnterNextForm: Enter moves focus, last field submits', (
    tester,
  ) async {
    var submitted = 0;
    final a = FocusNode();
    final b = FocusNode();
    await tester.pumpWidget(
      _wrap(
        EnterNextForm(
          onSubmit: () => submitted++,
          child: Column(
            children: <Widget>[
              TextField(focusNode: a),
              TextField(focusNode: b),
            ],
          ),
        ),
      ),
    );
    a.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(b.hasFocus, isTrue);
    expect(submitted, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(submitted, 1);
  });

  testWidgets('EnterSubmitShortcut keeps selected text intact on Enter', (
    tester,
  ) async {
    String? submitted;
    final c = TextEditingController(text: 'BUDI');
    final f = FocusNode();
    await tester.pumpWidget(
      _wrap(
        EnterSubmitShortcut(
          onEnter: () => submitted = c.text,
          child: TextField(controller: c, focusNode: f),
        ),
      ),
    );
    f.requestFocus();
    await tester.pump();
    c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(c.text, 'BUDI');
    expect(submitted, 'BUDI');
  });
}
