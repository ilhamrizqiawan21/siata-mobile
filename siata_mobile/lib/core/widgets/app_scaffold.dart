import 'package:material_ui/material_ui.dart';

import '../theme/design_tokens.dart';

/// Responsive Garuda page scaffold with crisp header, optional small context
/// breadcrumb trail, and light/dark token alignment.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.body,
    this.actions,
    this.leading,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.maxBodyWidth,
    this.showBackButton,
    this.backgroundColor,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final double? maxBodyWidth;
  final bool? showBackButton;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final tokens = SiataTokens.of(context);
    final canPop = showBackButton ?? Navigator.of(context).canPop();

    Widget content = body;
    if (maxBodyWidth != null) {
      content = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBodyWidth!),
          child: body,
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor ?? tokens.bg,
      appBar: AppBar(
        backgroundColor: tokens.card,
        foregroundColor: tokens.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading:
            leading ??
            (canPop
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.of(context).maybePop(),
                  )
                : null),
        titleSpacing: (leading == null && !canPop) ? SiataSpacing.s4 : 0,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SiataTypography.xl.copyWith(color: tokens.text),
            ),
            if (subtitle != null && subtitle!.isNotEmpty)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SiataTypography.xs.copyWith(color: tokens.textMuted),
              ),
          ],
        ),
        actions: actions,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: tokens.border),
        ),
      ),
      body: content,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
