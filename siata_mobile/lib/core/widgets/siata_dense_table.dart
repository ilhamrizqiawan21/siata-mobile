import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';

class SiataTableColumn<T> {
  const SiataTableColumn({
    required this.label,
    required this.text,
    this.numeric = false,
    this.flex = 1,
    this.minWidth = 72,
  });

  final String label;
  final String Function(T row) text;
  final bool numeric;
  final int flex;
  final double minWidth;
}

/// Dense Garuda table matching the design spec: soft primary-tinted header,
/// no zebra striping, no vertical borders, right-aligned tabular numeric values.
class SiataDenseTable<T> extends StatelessWidget {
  const SiataDenseTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.selectedIndex,
  });

  final List<SiataTableColumn<T>> columns;
  final List<T> rows;
  final void Function(T row, int index)? onRowTap;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final minTotal = columns.fold<double>(
          0,
          (double sum, SiataTableColumn<T> c) => sum + c.minWidth,
        );
        final totalFlex = columns.fold<int>(
          0,
          (int sum, SiataTableColumn<T> c) => sum + c.flex,
        );
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : minTotal;
        final extra = (available - minTotal).clamp(0.0, double.infinity);
        final widths = <double>[
          for (final col in columns)
            col.minWidth + extra * col.flex / totalFlex,
        ];
        final totalWidth = widths.fold<double>(
          0,
          (double a, double b) => a + b,
        );

        return Container(
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(SiataRadius.card),
            border: Border.all(color: tokens.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: totalWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    color: tokens.primarySoft,
                    padding: const EdgeInsets.symmetric(
                      vertical: SiataSpacing.s2 + 2,
                    ),
                    child: Row(
                      children: <Widget>[
                        for (var i = 0; i < columns.length; i++)
                          SizedBox(
                            width: widths[i],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: SiataSpacing.s3,
                              ),
                              child: Text(
                                columns[i].label,
                                textAlign: columns[i].numeric
                                    ? TextAlign.right
                                    : TextAlign.left,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SiataTypography.xs.copyWith(
                                  color: tokens.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1, thickness: 1, color: tokens.border),
                  for (var r = 0; r < rows.length; r++) ...<Widget>[
                    InkWell(
                      onTap: onRowTap == null
                          ? null
                          : () => onRowTap!(rows[r], r),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        color: selectedIndex == r
                            ? tokens.primarySoft.withValues(alpha: 0.6)
                            : Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          vertical: SiataSpacing.s2 + 2,
                        ),
                        child: Row(
                          children: <Widget>[
                            for (var c = 0; c < columns.length; c++)
                              SizedBox(
                                width: widths[c],
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: SiataSpacing.s3,
                                  ),
                                  child: Text(
                                    columns[c].text(rows[r]),
                                    textAlign: columns[c].numeric
                                        ? TextAlign.right
                                        : TextAlign.left,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SiataTypography.sm.copyWith(
                                      color: tokens.text,
                                      fontFeatures: columns[c].numeric
                                          ? SiataTypography.tabularFeatures
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (r < rows.length - 1)
                      Divider(height: 1, thickness: 1, color: tokens.border),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
