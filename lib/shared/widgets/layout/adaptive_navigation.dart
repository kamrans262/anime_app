import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../branding/brand_icon.dart';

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

 
/// One full-height selection capsule contains both the icon and its label.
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
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < destinations.length; index++) ...[
              if (index > 0) const SizedBox(width: 2),
              Expanded(
                child: _FloatingDestination(
                  destination: destinations[index],
                  selected: selectedIndex == index,
                  onTap: () => onSelected(index),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _FloatingDestination extends StatelessWidget {
  const _FloatingDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });
  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.navigationSelected
        : AppColors.navigationInactive;
    const radius = BorderRadius.all(Radius.circular(AppRadius.pill));
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        key: ValueKey('bottom-tab-${destination.glyph.name}'),
        duration: AppMotion.of(context, AppMotion.press),
        curve: AppMotion.curve,
        constraints: const BoxConstraints(minHeight: 62),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.navigationIndicator
              : Colors.transparent,
          borderRadius: radius,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: color.withValues(alpha: 0.12),
            highlightColor: color.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 2,
                vertical: 6,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  BrandIcon(destination.glyph, color: color, size: 23),
                  const SizedBox(height: 4),
                  Text(
                    destination.label,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontSize: 11,
                      fontWeight: selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
