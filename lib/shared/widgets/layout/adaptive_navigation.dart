import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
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
            child: Material(
              key: const ValueKey('floating-bottom-navigation'),
              color: AppColors.navigationSurface,
              elevation: 8,
              shadowColor: Colors.black54,
              shape: const StadiumBorder(
                side: BorderSide(color: AppColors.navigationBorder),
              ),
              clipBehavior: Clip.antiAlias,
              child: NavigationBar(
                height: 72,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                indicatorColor: AppColors.navigationIndicator,
                selectedIndex: widget.selectedIndex,
                onDestinationSelected: widget.onSelected,
                destinations: [
                  for (final d in widget.destinations)
                    NavigationDestination(
                      icon: BrandIcon(d.glyph, color: AppColors.navigationInactive),
                      selectedIcon: BrandIcon(d.glyph, color: AppColors.navigationSelected),
                      label: d.label,
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}
