import 'package:material_ui/material_ui.dart';

import 'calculator_model.dart';

Future<void> showCalculator(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext ctx) => const _CalculatorSheet(),
  );
}

class _CalculatorSheet extends StatefulWidget {
  const _CalculatorSheet();

  @override
  State<_CalculatorSheet> createState() => _CalculatorSheetState();
}

class _CalculatorSheetState extends State<_CalculatorSheet> {
  final CalculatorModel _m = CalculatorModel();

  static const List<List<String>> _keys = <List<String>>[
    <String>['7', '8', '9', '÷'],
    <String>['4', '5', '6', '×'],
    <String>['1', '2', '3', '−'],
    <String>['0', '.', 'C', '+'],
    <String>['='],
  ];

  void _press(String k) {
    setState(() {
      if (k == 'C') {
        _m.clear();
      } else if (k == '=') {
        _m.equals();
      } else if ('+−×÷'.contains(k)) {
        _m.operator(k);
      } else {
        _m.digit(k);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              alignment: Alignment.centerRight,
              child: Text(
                _m.display,
                key: const Key('calc-display'),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            for (final row in _keys)
              Row(
                children: <Widget>[
                  for (final k in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(3),
                        child: FilledButton(
                          onPressed: () => _press(k),
                          child: Text(k, style: const TextStyle(fontSize: 20)),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
