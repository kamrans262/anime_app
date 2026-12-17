import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Bounded, one-shot entrance. No timers or repeating animations.
class MotionEntrance extends StatelessWidget {
  const MotionEntrance({super.key, required this.child, this.order = 0});
  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delay = order.clamp(0, 5).toInt() * 22;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: AppMotion.tab.inMilliseconds + delay),
      curve: Interval(delay / (AppMotion.tab.inMilliseconds + delay), 1, curve: AppMotion.curve),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset(0, 8 * (1 - value)), child: child),
      ),
    );
  }
}
