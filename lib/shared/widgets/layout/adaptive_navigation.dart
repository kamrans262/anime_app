import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../branding/brand_icon.dart';
import '../../animations/app_press_effect.dart';

class AppDestination {
  const AppDestination(this.label, this.glyph);
  final String label;
  final BrandGlyph glyph;
}

class AdaptiveNavigation extends StatefulWidget {
  const AdaptiveNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
  });
  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget child;

  @override
  State<AdaptiveNavigation> createState() => _AdaptiveNavigationState();
}

class _AdaptiveNavigationState extends State<AdaptiveNavigation> {
  final _contentKey = GlobalKey();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (AppBreakpoints.useRail(constraints.maxWidth)) {
        return Row(
          children: [
            NavigationRail(
              scrollable: true,
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: widget.onSelected,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in widget.destinations)
                  NavigationRailDestination(
                    icon: BrandIcon(d.glyph),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: KeyedSubtree(key: _contentKey, child: widget.child),
            ),
          ],
        );
      }
      return Column(
        children: [
          Expanded(
            child: KeyedSubtree(key: _contentKey, child: widget.child),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: FloatingBottomNavigation(
              destinations: widget.destinations,
              selectedIndex: widget.selectedIndex,
              onSelected: widget.onSelected,
            ),
          ),
        ],
      );
    },
  );
}

/// A round selection contains both the icon and its label. Large text
/// uses a flexible pill instead of shrinking accessible labels.
class FloatingBottomNavigation extends StatelessWidget {
  const FloatingBottomNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });
  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('floating-bottom-navigation'),
    color: AppColors.navigationSurface,
    surfaceTintColor: Colors.transparent,
    elevation: 8,
    shadowColor: Colors.black54,
    shape: const StadiumBorder(
      side: BorderSide(color: AppColors.navigationBorder),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotWidth =
              (constraints.maxWidth - (destinations.length - 1) * 2) /
              destinations.length;
          final circular =
              MediaQuery.textScalerOf(context).scale(11) <= 13 &&
              slotWidth >= 48;
          final diameter = slotWidth.clamp(48.0, 64.0).toDouble();
          Widget row(double position) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < destinations.length; index++) ...[
                  if (index > 0) const SizedBox(width: 2),
                  Expanded(
                    child: _FloatingDestination(
                      destination: destinations[index],
                      selected: selectedIndex == index,
                      diameter: circular ? diameter : null,
                      indicatorBehind: circular,
                      emphasis: circular ? (1 - (position - index).abs()).clamp(0.0, 1.0).toDouble() : (selectedIndex == index ? 1 : 0),
                      onTap: () {
                        if (index != selectedIndex) HapticFeedback.selectionClick();
                        onSelected(index);
                      },
                    ),
                  ),
                ],
              ],
            ),
          );
          if (!circular) return row(selectedIndex.toDouble());
          return TweenAnimationBuilder<double>(
            tween: Tween(end: selectedIndex.toDouble()),
            duration: AppMotion.of(context, AppMotion.page),
            curve: AppMotion.curve,
            builder: (context, position, _) => Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(
                  left: position * (slotWidth + 2) + (slotWidth - diameter) / 2,
                  child: IgnorePointer(
                    child: Container(
                      key: const ValueKey('sliding-navigation-indicator'),
                      width: diameter,
                      height: diameter,
                      decoration: const BoxDecoration(
                        color: AppColors.navigationIndicator,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                row(position),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _FloatingDestination extends StatelessWidget {
  const _FloatingDestination({
    required this.destination,
    required this.selected,
    required this.diameter,
    required this.indicatorBehind,
    required this.emphasis,
    required this.onTap,
  });
  final AppDestination destination;
  final bool selected;
  final double? diameter;
  final bool indicatorBehind;
  final double emphasis;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color.lerp(
      AppColors.navigationInactive, AppColors.navigationSelected, emphasis,
    )!;
    const radius = BorderRadius.all(Radius.circular(AppRadius.pill));
    final circular = diameter != null;
    return Semantics(
      selected: selected,
      button: true,
      child: AppPressEffect(
        enabled: true,
        child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          splashColor: color.withValues(alpha: 0.12),
          highlightColor: color.withValues(alpha: 0.08),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Center(
              child: AnimatedContainer(
                key: ValueKey('bottom-tab-${destination.glyph.name}'),
                duration: AppMotion.of(context, AppMotion.selection),
                curve: AppMotion.curve,
                width: diameter ?? double.infinity,
                height: diameter,
                constraints: const BoxConstraints(minHeight: 48),
                decoration: BoxDecoration(
                  color: selected && !indicatorBehind
                      ? AppColors.navigationIndicator
                      : Colors.transparent,
                  shape: circular ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: circular ? null : radius,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: circular ? 3 : 2,
                  vertical: circular ? 3 : 6,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      scale: selected ? 1.06 : 1,
                      duration: AppMotion.of(context, AppMotion.selection),
                      curve: AppMotion.settle,
                      child: BrandIcon(destination.glyph, color: color, size: 23),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      destination.label,
                      maxLines: circular ? 1 : null,
                      overflow: circular ? TextOverflow.ellipsis : null,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                        fontSize: 11,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
