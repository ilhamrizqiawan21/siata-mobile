import 'package:material_ui/material_ui.dart';

/// A [header] followed by a [body] that fills the remaining height, or that
/// scrolls together with the header when the height is below [compactBelow].
///
/// The header always stays the first sliver of the same scroll view, so its
/// element (and any focused text field inside it) survives the switch. That
/// matters because the on-screen keyboard shrinks the available height: a
/// layout that swaps `Column` for `SingleChildScrollView` remounts the field,
/// the field loses focus, the keyboard closes, the height grows back and the
/// keyboard flickers open and closed.
class AdaptiveFillLayout extends StatelessWidget {
  const AdaptiveFillLayout({
    super.key,
    required this.compactBelow,
    required this.header,
    required this.body,
    this.compactBody,
    this.footer,
  });

  /// Height (before text scaling) below which the layout becomes compact.
  final double compactBelow;

  final Widget header;

  /// Fills the remaining height in the regular layout.
  final Widget body;

  /// Used instead of [body] in the compact layout, where the height is
  /// unbounded; give it a fixed height if [body] needs bounded constraints.
  final Widget? compactBody;

  /// Placed below the body in both layouts.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final scale = MediaQuery.textScalerOf(context).scale(1.0);
        final compact = box.maxHeight < compactBelow * scale;
        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(child: header),
            if (compact)
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[compactBody ?? body, ?footer],
                ),
              )
            else
              SliverFillRemaining(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: body),
                    ?footer,
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
