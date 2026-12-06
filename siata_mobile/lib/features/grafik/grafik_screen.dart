import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/format/money.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/gradient_header.dart';
import '../../core/widgets/lv_button.dart';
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
    final colors = SiataColors.of(context);
    final rawRows = ref.watch(nasabahListProvider).value ?? <NasabahRow>[];
    final rows = List<NasabahRow>.of(rawRows)
      ..sort((NasabahRow a, NasabahRow b) => a.nomor.compareTo(b.nomor));

    return Scaffold(
      appBar: AppBar(
        foregroundColor: colors.foreColor,
        flexibleSpace: const GradientHeader(height: double.infinity),
        title: const Text('Grafik Saldo Nasabah'),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 200,
                  child: LvButton(
                    caption: _showNames ? 'Sembunyikan Nama' : 'Tampilkan Nama',
                    height: 38,
                    onPressed: () => setState(() => _showNames = !_showNames),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada data nasabah',
                          style: TextStyle(color: colors.foreColor),
                        ),
                      )
                    : _SaldoBarChart(
                        rows: rows,
                        showNames: _showNames,
                        colors: colors,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaldoBarChart extends StatelessWidget {
  const _SaldoBarChart({
    required this.rows,
    required this.showNames,
    required this.colors,
  });

  final List<NasabahRow> rows;
  final bool showNames;
  final SiataColors colors;

  @override
  Widget build(BuildContext context) {
    final maxSaldo = rows.fold<int>(
      0,
      (int maxVal, NasabahRow r) => r.saldo > maxVal ? r.saldo : maxVal,
    );
    final maxY = maxSaldo <= 0 ? 1000.0 : (maxSaldo * 1.15);
    final barColor = Theme.of(context).colorScheme.primary;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final perBar = showNames ? 88.0 : 48.0;
        final chartWidth = rows.length > 10
            ? math.max(box.maxWidth, rows.length * perBar)
            : math.max(box.maxWidth, rows.length * (showNames ? 72.0 : 36.0));

        return Container(
          padding: const EdgeInsets.fromLTRB(8, 16, 12, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(100.0, chartWidth - 20),
              height: box.maxHeight - 24,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      left: BorderSide(color: Colors.black54),
                      bottom: BorderSide(color: Colors.black54),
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
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 10,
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
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 10,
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
                            color: barColor,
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
