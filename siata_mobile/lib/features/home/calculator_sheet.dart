import 'package:material_ui/material_ui.dart';

import '../../core/theme/design_tokens.dart';
import '../../core/widgets/siata_button.dart';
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
    final tokens = SiataTokens.of(context);
    return SafeArea(
      child: Container(
        color: tokens.card,
        padding: const EdgeInsets.all(SiataSpacing.s4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Calculator',
                style: SiataTypography.base.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SiataSpacing.s2),
              Container(
                padding: const EdgeInsets.all(SiataSpacing.s3),
                decoration: BoxDecoration(
                  color: tokens.cardSubtle,
                  borderRadius: BorderRadius.circular(SiataRadius.control),
                  border: Border.all(color: tokens.border),
                ),
                alignment: Alignment.centerRight,
                child: Text(
                  _m.display,
                  key: const Key('calc-display'),
                  style: SiataTypography.kpi.copyWith(color: tokens.text),
                ),
              ),
              const SizedBox(height: SiataSpacing.s3),
              for (final row in _keys)
                Padding(
                  padding: const EdgeInsets.only(bottom: SiataSpacing.s1 + 2),
                  child: Row(
                    children: <Widget>[
                      for (var i = 0; i < row.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: SiataSpacing.s1 + 2),
                        Expanded(
                          child: SiataButton(
                            label: row[i],
                            variant: row[i] == '='
                                ? SiataButtonVariant.primary
                                : SiataButtonVariant.secondary,
                            onPressed: () => _press(row[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
