import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/widgets/design_system.dart';
import '../nasabah/nasabah_service.dart';

class GrafikScreen extends ConsumerStatefulWidget {
  const GrafikScreen({super.key});

  @override
  ConsumerState<GrafikScreen> createState() => _GrafikScreenState();
}

class _GrafikScreenState extends ConsumerState<GrafikScreen> {
  bool _showNames = false;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final rows = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];

    return AppScaffold(
      title: 'Grafik Saldo Nasabah',
      subtitle: 'Operasional / Balance',
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(SiataSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: SiataSpacing.s3,
                runSpacing: SiataSpacing.s2,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    'Saldo per nasabah · Rupiah',
                    style: SiataTypography.xs.copyWith(
                      color: tokens.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SiataButton(
                    label: _showNames ? 'Sembunyikan Nama' : 'Tampilkan Nama',
                    variant: SiataButtonVariant.secondary,
                    icon: _showNames
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    minHeight: SiataSizes.compactButtonHeight,
                    onPressed: () => setState(() => _showNames = !_showNames),
                  ),
                ],
              ),
              const SizedBox(height: SiataSpacing.s3),
              Expanded(
                child: rows.isEmpty
                    ? const Center(
                        child: SiataStateView(
                          kind: SiataEmptyKind.empty,
                          title: 'Belum ada data nasabah',
                        ),
                      )
                    : _SaldoBarChart(rows: rows, showNames: _showNames),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaldoBarChart extends StatelessWidget {
  const _SaldoBarChart({required this.rows, required this.showNames});

  final List<NasabahRow> rows;
  final bool showNames;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final maxSaldo = rows.fold<int>(
      0,
      (int maxVal, NasabahRow r) => r.saldo > maxVal ? r.saldo : maxVal,
    );
    final maxY = maxSaldo <= 0 ? 1000.0 : (maxSaldo * 1.15);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final perBar = showNames ? 88.0 : 48.0;
        final chartWidth = rows.length > 10
            ? math.max(box.maxWidth, rows.length * perBar)
            : math.max(box.maxWidth, rows.length * (showNames ? 72.0 : 36.0));

        return SiataSectionCard(
          padding: const EdgeInsets.fromLTRB(
            SiataSpacing.s2,
            SiataSpacing.s4,
            SiataSpacing.s3,
            SiataSpacing.s2,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(100.0, chartWidth - 24),
              height: math.max(180.0, box.maxHeight - 28),
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    show: true,
                    getDrawingHorizontalLine: (_) =>
                        FlLine(color: tokens.border, strokeWidth: 1),
                    getDrawingVerticalLine: (_) =>
                        FlLine(color: tokens.border, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      left: BorderSide(color: tokens.border),
                      bottom: BorderSide(color: tokens.border),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem:
                          (
                            BarChartGroupData group,
                            int groupIndex,
                            BarChartRodData rod,
                            int rodIndex,
                          ) {
                            final row = rows[group.x];
                            return BarTooltipItem(
                              '${row.nomor}. ${row.nama}\nRp ${fmtRp(row.saldo)}',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            );
                          },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 64,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          if (value == meta.max && maxSaldo > 0) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              fmtRp(value.round()),
                              style: SiataTypography.xs.copyWith(
                                fontSize: 10,
                                color: tokens.textMuted,
                                fontFeatures: SiataTypography.tabularFeatures,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: showNames ? 56 : 30,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final idx = value.round();
                          if (idx < 0 || idx >= rows.length) {
                            return const SizedBox.shrink();
                          }
                          final r = rows[idx];
                          final label = showNames
                              ? '${r.nomor}. ${r.nama}'
                              : '${r.nomor}';
                          return SideTitleWidget(
                            meta: meta,
                            space: 4,
                            child: SizedBox(
                              width: showNames ? 76 : 40,
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                maxLines: showNames ? 2 : 1,
                                overflow: TextOverflow.ellipsis,
                                style: SiataTypography.xs.copyWith(
                                  fontSize: 10,
                                  color: tokens.text,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: <BarChartGroupData>[
                    for (var i = 0; i < rows.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: <BarChartRodData>[
                          BarChartRodData(
                            toY: rows[i].saldo.toDouble(),
                            width: showNames ? 24 : 18,
                            color: tokens.primary,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(3),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
