import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// Adds pointer feedback without taking ownership of the button's tap gesture.
class AppPressEffect extends StatefulWidget {
  const AppPressEffect({
    super.key,
    required this.child,
    required this.enabled,
  });

  final Widget child;
  final bool enabled;

  @override
  State<AppPressEffect> createState() => _AppPressEffectState();
}

class _AppPressEffectState extends State<AppPressEffect> {
  int? _pointer;

  @override
  void didUpdateWidget(covariant AppPressEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _pointer = null;
  }

  void _release(PointerEvent event) {
    if (_pointer == event.pointer) setState(() => _pointer = null);
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return Listener(
      onPointerDown: (event) {
        if (widget.enabled && _pointer == null) {
          setState(() => _pointer = event.pointer);
        }
      },
      onPointerUp: _release,
      onPointerCancel: _release,
      child: AnimatedScale(
        scale: _pointer == null ? 1 : 0.98,
        duration: AppMotion.press,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}
