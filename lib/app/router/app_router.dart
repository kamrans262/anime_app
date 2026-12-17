import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/catalog/presentation/route_detail_screen.dart';
import '../../features/diagnostics/presentation/foundation_screen.dart';
import '../../features/explore/presentation/explore_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/latest_screen.dart';
import '../../features/library/presentation/library_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/splash/application/startup_provider.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../shared/widgets/buttons/app_button.dart';
import '../../shared/widgets/layout/app_header.dart';
import '../../shared/widgets/layout/app_scaffold.dart';
import '../shell/app_shell.dart';
import 'app_routes.dart';

class RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = RouterRefresh();
  ref.listen(startupProvider, (_, _) => refresh.refresh());
  ref.listen(authProvider, (_, _) => refresh.refresh());
  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (context, state) {
      if (state.uri.hasScheme || state.uri.hasAuthority) {
        return AppRoutes.platformDestination(state.uri);
      }
      final path = state.uri.path;
      final starting = ref.read(startupProvider).isLoading;
      final member = ref.read(memberScopeProvider);
      if (starting && path != AppRoutes.startup) {
        return AppRoutes.startupFor(
          path == AppRoutes.signIn
              ? state.uri.queryParameters['next'] ?? AppRoutes.home
              : path,
        );
      }
      if (path == AppRoutes.startup && !starting) {
        return AppRoutes.safeDestination(state.uri.queryParameters['next']);
      }
      if (path == '/') return AppRoutes.home;
      if (path == AppRoutes.notifications && member == null) {
        return AppRoutes.loginFor(path);
      }
      if (path == AppRoutes.signIn && member != null) {
        return AppRoutes.safeDestination(state.uri.queryParameters['next']);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.startup, builder: (_, _) => const SplashScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (_, _) => const ExploreScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.schedule,
                builder: (_, _) => const ScheduleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (_, _) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: AppRoutes.latest, builder: (_, _) => const LatestScreen()),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (_, state) => SignInScreen(
          returnTo: AppRoutes.safeDestination(
            state.uri.queryParameters['next'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/anime/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return id == null || id <= 0
              ? const UnknownRouteScreen()
              : AnimeRouteScreen(id: id);
        },
      ),
      GoRoute(
        path: '/episode/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          return id == null || id <= 0
              ? const UnknownRouteScreen()
              : EpisodeRouteScreen(id: id);
        },
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.diagnostics,
          builder: (_, _) => const FoundationScreen(),
        ),
    ],
    errorBuilder: (_, _) => const UnknownRouteScreen(),
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});
  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppHeader(title: 'Page unavailable'),
    body: Column(
      children: [
        const Text('This destination is unavailable.'),
        AppButton(
          label: 'Back to Home',
          onPressed: () => context.go(AppRoutes.home),
        ),
      ],
    ),
  );
}
