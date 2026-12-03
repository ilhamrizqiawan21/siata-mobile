import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class TableColumn<T> {
  const TableColumn({
    required this.label,
    required this.text,
    this.compare,
    this.alignRight = false,
    this.flex = 1,
  });

  final String label;
  final String Function(T row) text;

  /// Sort key; falls back to the displayed text when null.
  final Comparable<Object> Function(T row)? compare;
  final bool alignRight;
  final int flex;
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
    return Column(
      children: <Widget>[
        Container(
          decoration: BoxDecoration(gradient: colors.gradient()),
          child: Row(
            children: <Widget>[
              for (var i = 0; i < widget.columns.length; i++)
                Expanded(
                  flex: widget.columns[i].flex,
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
                      : (index.isEven ? colors.tabWarna1 : colors.tabWarna2),
                  child: Row(
                    children: <Widget>[
                      for (final col in widget.columns)
                        Expanded(
                          flex: col.flex,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            child: Text(
                              col.text(row),
                              textAlign: col.alignRight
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
    );
  }
}
