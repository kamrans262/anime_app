import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_tokens.dart';

class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppSizes.contentMax,
  });
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: constraints.maxWidth >= AppBreakpoints.expanded
                ? AppSpacing.xxl
                : AppSpacing.lg,
          ),
          child: child,
        ),
      ),
    ),
  );
}
