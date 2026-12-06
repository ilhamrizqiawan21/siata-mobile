import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Panel title bar painted with the SETTING gradient (GRAMODE) and FORECOLOR.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    this.title,
    this.height = 40,
    this.child,
    this.alignment = Alignment.centerLeft,
  });

  final String? title;
  final double height;
  final Widget? child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = SiataColors.of(context);
    return Container(
      height: height,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(gradient: colors.gradient()),
      child:
          child ??
          (title == null
              ? null
              : Text(
                  title!,
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                )),
    );
  }
}
