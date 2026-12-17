import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/features/library/application/local_saved.dart';

import '../fixtures/memory_saved_store.dart';

import 'package:anime_app/core/network/json_contract.dart' as api;
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/catalog/application/catalog_providers.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/player/application/watch_catalog.dart';
import 'package:anime_app/features/player/presentation/episode_screen.dart';
import 'package:anime_app/features/catalog/presentation/widgets/anime_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'watch screen has numbered seasons and episodes, related pairs and no unavailable WebView',
    (tester) async {
      const episode = Episode(
        id: 1,
        seasonId: 1,
        animeId: 1,
        seasonNumber: 1,
        number: 1,
        title: 'Fixture episode',
      );
      const next = Episode(
        id: 2,
        seasonId: 1,
        animeId: 1,
        seasonNumber: 1,
        number: 2,
        title: 'Second episode',
      );
      const season = Season(
        id: 1,
        animeId: 1,
        animeTitle: 'Fixture anime',
        number: 1,
        title: 'Season one',
        status: 'ongoing',
      );
      const other = Season(
        id: 2,
        animeId: 1,
        animeTitle: 'Fixture anime',
        number: 2,
        title: 'Season two',
        status: 'ongoing',
      );
      final container = ProviderContainer(
        overrides: [
          memberScopeProvider.overrideWithValue(null),
          savedStoreProvider.overrideWith((ref) async => MemorySavedStore()),
          episodeProvider(1).overrideWith(
            (ref) async =>
                const CachedValue(episode, stale: false, fromCache: false),
          ),
          animeDetailsProvider(1).overrideWith(
            (ref) async => const CachedValue(
              Anime(
                id: 1,
                title: 'Fixture anime',
                slug: 'fixture',
                status: 'ongoing',
              ),
              stale: false,
              fromCache: false,
            ),
          ),
          seasonsProvider(1).overrideWith(
            (ref) async => const CachedValue(
              <Season>[season, other],
              stale: false,
              fromCache: false,
            ),
          ),
          episodePageProvider((1, 1)).overrideWith(
            (ref) async => const CachedValue(
              api.Page<Episode>(
                items: [next, episode],
                current: 1,
                last: 1,
                total: 2,
              ),
              stale: false,
              fromCache: false,
            ),
          ),
          episodePageProvider((2, 1)).overrideWith(
            (ref) async => const CachedValue(
              api.Page<Episode>(items: [], current: 1, last: 1, total: 0),
              stale: false,
              fromCache: false,
            ),
          ),
          episodeRailIndexProvider(1).overrideWith((ref) async => 0),
          sourcesProvider(1).overrideWith((ref) async => const <VideoSource>[]),
          relatedAnimeProvider(1).overrideWith(
            (ref) async => const RelatedCatalog([
              Anime(id: 2, title: 'Related A', slug: 'a', status: 'ongoing'),
              Anime(id: 3, title: 'Related B', slug: 'b', status: 'ongoing'),
            ], genreMatched: true),
          ),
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
      expect(find.text('Fixture anime'), findsOneWidget);
      expect(find.text('S1'), findsOneWidget);
      expect(find.text('S2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.byTooltip('Watch progress'), findsOneWidget);
      expect(find.text('Related'), findsOneWidget);
      final cards = find.byType(AnimeCard);
      expect(cards, findsNWidgets(2));
      expect(
        tester.getTopLeft(cards.at(0)).dy,
        tester.getTopLeft(cards.at(1)).dy,
      );
      await tester.tap(find.text('S2'));
      await tester.pumpAndSettle();
      expect(find.text('No published episodes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'active episode maps to ascending rail index across descending pages',
    () async {
      Episode e(int n) => Episode(
        id: n,
        seasonId: 1,
        animeId: 1,
        seasonNumber: 1,
        number: n,
        title: 'Episode $n',
      );
      final read = <int>[];
      final index = await locateEpisodeIndex(e(5), (page) async {
        read.add(page);
        final start = 45 - (page - 1) * 20;
        return api.Page<Episode>(
          items: [for (var n = start; n > 0 && n > start - 20; n--) e(n)],
          current: page,
          last: 3,
          total: 45,
        );
      });
      expect(index, 4);
      expect(read.length, lessThanOrEqualTo(3));
    },
  );
}
