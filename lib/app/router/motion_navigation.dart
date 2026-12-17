import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';

/// A short reversible route transition. Embedded playback still owns its
/// native fullscreen and media controls; no platform-view duplication.
CustomTransitionPage<void> motionPage(
  BuildContext context,
  GoRouterState state,
  Widget child,
) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: AppMotion.of(context, AppMotion.page),
  reverseTransitionDuration: AppMotion.of(context, AppMotion.standard),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final progress = animation.drive(CurveTween(curve: AppMotion.curve));
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: progress.drive(Tween(begin: const Offset(0.025, 0.02), end: Offset.zero)),
        child: child,
      ),
    );
  },
);

/// Keep branch navigators mounted so tabs retain their scroll, query and
/// route state. Only the active branch participates in painting and input.
class MotionBranchContainer extends StatefulWidget {
  const MotionBranchContainer({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;

  @override
  State<MotionBranchContainer> createState() => _MotionBranchContainerState();
}

class _MotionBranchContainerState extends State<MotionBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, value: 1, duration: AppMotion.tab);
  late final Animation<double> _progress = _controller.drive(CurveTween(curve: AppMotion.curve));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant MotionBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (var i = 0; i < widget.children.length; i++)
        Offstage(
          offstage: i != widget.index,
          child: TickerMode(
            enabled: i == widget.index,
            child: FadeTransition(
              opacity: _progress,
              child: SlideTransition(
                position: _progress.drive(Tween(begin: const Offset(0, 0.018), end: Offset.zero)),
                child: widget.children[i],
              ),
            ),
          ),
        ),
    ],
  );
}
