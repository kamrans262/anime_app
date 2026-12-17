import 'dart:async';

import 'package:anime_app/features/library/application/local_saved.dart';

import '../fixtures/memory_saved_store.dart';

import 'package:anime_app/shared/widgets/layout/adaptive_navigation.dart';

import 'package:anime_app/app/app.dart';
import 'package:anime_app/features/library/application/library_providers.dart';
import 'package:anime_app/features/auth/presentation/sign_in_screen.dart';
import 'package:anime_app/features/notifications/application/notification_providers.dart';
import 'package:anime_app/features/notifications/domain/notification_models.dart';
import 'package:anime_app/core/network/json_contract.dart' as api;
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

  @override
  Future<void> login({
    required String email,
    required String password,
    String deviceName = 'Donghua4All mobile',
  }) async {
    state = AsyncData(
      MemberSession(
        token: 'a' * 64,
        expiresAt: DateTime.utc(2099),
        member: Member(
          id: 1,
          name: 'Fixture',
          email: email,
          emailVerified: true,
        ),
      ),
    );
  }
}

class SlowAuth extends AuthController {
  final Completer<MemberSession?> pending = Completer();
  @override
  Future<MemberSession?> build() => pending.future;
}

void main() {
  testWidgets(
    'Home and rounded navigation appear before session restore completes',
    (tester) async {
      final auth = SlowAuth();
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(() => auth),
          homeProvider.overrideWith(
            (ref) async => const CachedValue(
              HomeFeed(featured: [], latest: [], recent: []),
              stale: false,
              fromCache: false,
            ),
          ),
          cachedHomeProvider.overrideWith((ref) async => null),
        ],
      );
      addTearDown(container.dispose);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const DonghuaApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(container.read(authProvider).isLoading, isTrue);
      expect(find.text('Latest episodes'), findsOneWidget);
      final bar = tester.widget<Material>(
        find.byKey(const ValueKey('floating-bottom-navigation')),
      );
      expect(bar.shape, isA<StadiumBorder>());
      auth.pending.complete(null);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'guest startup, adaptive navigation and protected notification route',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 844));
      final container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(GuestAuth.new),
          savedStoreProvider.overrideWith((ref) async => MemorySavedStore()),
          homeProvider.overrideWith(
            (ref) async => const CachedValue(
              HomeFeed(featured: [], latest: [], recent: []),
              stale: false,
              fromCache: false,
            ),
          ),
          cachedHomeProvider.overrideWith((ref) async => null),
          historyProvider.overrideWith((ref) => null),
          inboxProvider.overrideWith(
            (ref) => const AsyncData(
              NotificationInbox(
                api.Page<MemberNotification>(
                  items: [],
                  current: 1,
                  last: 1,
                  total: 0,
                ),
                0,
              ),
            ),
          ),
          notificationActionsProvider.overrideWith((ref) => null),
          latestPageProvider(1).overrideWith(
            (ref) async => const CachedValue(
              api.Page<Episode>(items: [], current: 1, last: 1, total: 0),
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
      expect(find.byType(FloatingBottomNavigation), findsOneWidget);
      await tester.tap(find.text('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('No saved anime yet'), findsOneWidget);
      expect(find.byType(SignInScreen), findsNothing);
      await tester.tap(find.text('Latest'));
      await tester.pumpAndSettle();
      expect(find.text('No episodes yet'), findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(840, 800));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('No episodes yet'), findsOneWidget);
      await tester.tap(find.byTooltip('Notifications'));
      await tester.pumpAndSettle();
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Continue as guest'), findsOneWidget);
      expect(
        tester.widget<SignInScreen>(find.byType(SignInScreen)).returnTo,
        AppRoutes.notifications,
      );
      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();
      expect(find.text('Latest episodes'), findsOneWidget);
      expect(tester.takeException(), isNull);
      container.read(appRouterProvider).go(AppRoutes.notifications);
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'fixture@example.com');
      await tester.enterText(fields.at(1), 'fixture-password');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('No notifications'), findsOneWidget);
      expect(find.byType(SignInScreen), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
