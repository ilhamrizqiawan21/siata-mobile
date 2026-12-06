import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class TableColumn<T> {
  const TableColumn({
    required this.label,
    required this.text,
    this.compare,
    this.alignRight = false,
    this.flex = 1,
    this.minWidth,
  });

  final String label;
  final String Function(T row) text;

  /// Sort key; falls back to the displayed text when null.
  final Comparable<Object> Function(T row)? compare;
  final bool alignRight;
  final int flex;
  final double? minWidth;
}

/// List with a sticky header. Tap a header to sort asc/desc; tap a row to
/// select it. Rows alternate TABWARNA1/TABWARNA2.
class DataTableView<T> extends StatefulWidget {
  const DataTableView({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.selectedIndex,
  });

  final List<TableColumn<T>> columns;
  final List<T> rows;
  final void Function(T row, int index)? onRowTap;
  final int? selectedIndex;

  @override
  State<DataTableView<T>> createState() => _DataTableViewState<T>();
}

class _DataTableViewState<T> extends State<DataTableView<T>> {
  int? _sortColumn;
  bool _ascending = true;

  List<T> _sorted() {
    final list = List<T>.of(widget.rows);
    final c = _sortColumn;
    if (c == null) return list;
    final col = widget.columns[c];
    Comparable<Object> key(T r) => col.compare?.call(r) ?? col.text(r);
    list.sort((T a, T b) => key(a).compareTo(key(b)));
    return _ascending ? list : list.reversed.toList();
  }

  void _onHeader(int i) {
    setState(() {
      if (_sortColumn == i) {
        _ascending = !_ascending;
      } else {
        _sortColumn = i;
        _ascending = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    final rows = _sorted();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final minWidths = <double>[
          for (final column in widget.columns) _minimumWidth(context, column),
        ];
        final minTotal = minWidths.fold<double>(0, (a, b) => a + b);
        final totalFlex = widget.columns.fold<int>(
          0,
          (int total, TableColumn<T> column) => total + column.flex,
        );
        final extra = (constraints.maxWidth - minTotal).clamp(
          0.0,
          double.infinity,
        );
        final widths = <double>[
          for (var i = 0; i < widget.columns.length; i++)
            minWidths[i] + extra * widget.columns[i].flex / totalFlex,
        ];
        final contentWidth = widths.fold<double>(0, (a, b) => a + b);

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: contentWidth,
            child: Column(
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(gradient: colors.gradient()),
                  child: Row(
                    children: <Widget>[
                      for (var i = 0; i < widget.columns.length; i++)
                        SizedBox(
                          width: widths[i],
                          child: InkWell(
                            onTap: () => _onHeader(i),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              child: Text(
                                widget.columns[i].label +
                                    (_sortColumn == i
                                        ? (_ascending ? ' ▲' : ' ▼')
                                        : ''),
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.ellipsis,
                                textAlign: widget.columns[i].alignRight
                                    ? TextAlign.right
                                    : TextAlign.left,
                                style: TextStyle(
                                  color: colors.foreColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (BuildContext context, int index) {
                      final row = rows[index];
                      final selected = widget.selectedIndex == index;
                      return InkWell(
                        onTap: () => widget.onRowTap?.call(row, index),
                        child: Container(
                          color: selected
                              ? Theme.of(context).colorScheme.primary
                              : (index.isEven
                                    ? colors.tabWarna1
                                    : colors.tabWarna2),
                          child: Row(
                            children: <Widget>[
                              for (var i = 0; i < widget.columns.length; i++)
                                SizedBox(
                                  width: widths[i],
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      widget.columns[i].text(row),
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: widget.columns[i].alignRight
                                          ? TextAlign.right
                                          : TextAlign.left,
                                      style: TextStyle(
                                        color: selected
                                            ? Colors.white
                                            : colors.tabHuruf,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  double _minimumWidth(BuildContext context, TableColumn<T> column) {
    final painter = TextPainter(
      text: TextSpan(
        text: column.label,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    return column.minWidth ?? painter.width + 16;
  }
}

/// Computes a minimum column width large enough to fit [label] (plus sort
/// arrow room) and every cell string in [values] without ellipsis truncation.
double tableColMinWidth(
  BuildContext context,
  String label,
  Iterable<String> values,
) {
  final scaler = MediaQuery.textScalerOf(context);
  double measure(String text, TextStyle style) {
    final p = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    return p.width;
  }

  var maxW = measure('$label ▲', const TextStyle(fontWeight: FontWeight.bold));
  for (final v in values) {
    final w = measure(v, const TextStyle());
    if (w > maxW) maxW = w;
  }
  return maxW + 20;
}
