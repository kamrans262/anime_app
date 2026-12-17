import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/core/network/json_contract.dart' as api;
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/anime_details/presentation/anime_details_screen.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/catalog/application/catalog_providers.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'anime details switches seasons and shows real episode fixtures',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(390, 844));
      const anime = Anime(
        id: 1,
        title: 'Fixture anime',
        slug: 'fixture',
        status: 'ongoing',
        description: 'A synopsis',
        genres: [NamedItem(id: 1, name: 'Fantasy', slug: 'fantasy')],
      );
      const seasons = [
        Season(
          id: 11,
          animeId: 1,
          animeTitle: 'Fixture anime',
          number: 1,
          title: 'First season',
          status: 'completed',
        ),
        Season(
          id: 12,
          animeId: 1,
          animeTitle: 'Fixture anime',
          number: 2,
          title: 'Second season',
          status: 'ongoing',
        ),
      ];
      final container = ProviderContainer(
        overrides: [
          memberScopeProvider.overrideWithValue(null),
          animeDetailsProvider(1).overrideWith(
            (ref) async =>
                const CachedValue(anime, stale: false, fromCache: false),
          ),
          seasonsProvider(1).overrideWith(
            (ref) async =>
                const CachedValue(seasons, stale: false, fromCache: false),
          ),
          for (final season in seasons)
            episodePageProvider((season.id, 1)).overrideWith(
              (ref) async => CachedValue(
                api.Page<Episode>(
                  items: [
                    Episode(
                      id: season.id,
                      seasonId: season.id,
                      animeId: 1,
                      seasonNumber: season.number,
                      number: 1,
                      title: 'Episode from season ${season.number}',
                    ),
                  ],
                  current: 1,
                  last: 1,
                  total: 1,
                ),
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
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const AnimeRouteScreen(id: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Fixture anime'), findsOneWidget);
      await tester.ensureVisible(find.text('Season 2'));
      await tester.tap(find.text('Season 2'));
      await tester.pumpAndSettle();
      expect(find.text('Second season'), findsOneWidget);
      expect(find.text('Episode from season 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
