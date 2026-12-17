import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// One-shot entrance. Reduced-motion settings bypass the effect entirely.
class AppEntrance extends StatelessWidget {
  const AppEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.page,
      curve: AppMotion.curve,
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, AppSpacing.md * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}
