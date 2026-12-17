import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/notifications/application/notification_providers.dart';
import '../../shared/widgets/branding/brand_icon.dart';
import '../../shared/widgets/buttons/app_icon_button.dart';
import '../../shared/widgets/layout/adaptive_navigation.dart';
import '../../shared/widgets/layout/app_header.dart';
import '../router/app_routes.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  static const destinations = [
    AppDestination('Home', BrandGlyph.home),
    AppDestination('Explore', BrandGlyph.explore),
    AppDestination('Schedule', BrandGlyph.schedule),
    AppDestination('Library', BrandGlyph.library),
    AppDestination('Profile', BrandGlyph.profile),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadCountProvider);
    return Scaffold(
      appBar: AppHeader(
        actions: [
          AppIconButton(
            tooltip: unread == 0
                ? 'Notifications'
                : 'Notifications, $unread unread',
            icon: Badge(
              isLabelVisible: unread > 0,
              label: Text(unread > 99 ? '99+' : '$unread'),
              child: const BrandIcon(BrandGlyph.notifications),
            ),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: true,
        child: AdaptiveNavigation(
          destinations: destinations,
          selectedIndex: navigationShell.currentIndex,
          onSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          child: navigationShell,
        ),
      ),
    );
  }
}
