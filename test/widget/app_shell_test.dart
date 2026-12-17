import 'package:anime_app/app/app.dart';
import 'package:anime_app/app/router/app_router.dart';
import 'package:anime_app/app/router/app_routes.dart';
import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/auth/domain/member.dart';
import 'package:anime_app/features/catalog/application/catalog_providers.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class GuestAuth extends AuthController {
  @override
  Future<MemberSession?> build() async => null;
}

void main() {
  testWidgets(
    'guest startup, adaptive navigation and protected notification route',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 844));
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(GuestAuth.new),
          homeProvider.overrideWith(
            (ref) async => const CachedValue(
              HomeFeed(featured: [], latest: [], recent: []),
              stale: false,
              fromCache: false,
            ),
          ),
          cachedHomeProvider.overrideWith((ref) async => null),
          scheduleProvider.overrideWith(
            (ref) async => const CachedValue<List<Season>>(
              [],
              stale: false,
              fromCache: false,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DonghuaApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Latest episodes'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.tap(find.text('Schedule'));
      await tester.pumpAndSettle();
      expect(find.text('No scheduled releases'), findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(840, 800));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('No scheduled releases'), findsOneWidget);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Continue as guest'), findsOneWidget);
      expect(
        Uri.parse(
          container
              .read(appRouterProvider)
              .routeInformationProvider
              .value
              .uri
              .toString(),
        ).path,
        AppRoutes.signIn,
      );
      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();
      expect(find.text('Latest episodes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
