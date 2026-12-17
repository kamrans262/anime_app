import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/catalog/application/catalog_providers.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/player/application/episode_navigation.dart';
import 'package:anime_app/features/player/presentation/episode_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('unavailable video sources never create a WebView', (
    tester,
  ) async {
    const episode = Episode(
      id: 1,
      seasonId: 1,
      animeId: 1,
      seasonNumber: 1,
      number: 1,
      title: 'Fixture episode',
    );
    final container = ProviderContainer(
      overrides: [
        memberScopeProvider.overrideWithValue(null),
        episodeProvider(1).overrideWith(
          (ref) async =>
              const CachedValue(episode, stale: false, fromCache: false),
        ),
        sourcesProvider(1).overrideWith((ref) async => const <VideoSource>[]),
        episodeNeighborsProvider(1)
            .overrideWith((ref) async => const EpisodeNeighbors()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const EpisodeRouteScreen(id: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No playback source available'), findsOneWidget);
    expect(find.text('Fixture episode'), findsOneWidget);
    expect(find.text('Sign in to save progress'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
