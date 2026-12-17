import 'package:anime_app/core/theme/app_colors.dart';
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/catalog/presentation/widgets/latest_episode_card.dart';
import 'package:anime_app/features/catalog/presentation/widgets/playable_anime_card.dart';
import 'package:anime_app/features/library/application/local_saved.dart';
import 'package:anime_app/shared/widgets/layout/two_column_grid.dart';
import 'package:anime_app/shared/widgets/media/app_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../fixtures/memory_saved_store.dart';

void main() {
  testWidgets('poster alignment is stable and compact save remains tappable', (
    tester,
  ) async {
    const anime = [
      Anime(id: 1, title: 'Short', slug: 'short', status: 'ongoing'),
      Anime(
        id: 2,
        title: 'A considerably longer title requiring a second line',
        slug: 'long',
        status: 'completed',
      ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          savedStoreProvider.overrideWith((ref) async => MemorySavedStore()),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: SizedBox(
              width: 360,
              child: SingleChildScrollView(
                child: TwoColumnGrid(
                  itemCount: 2,
                  itemBuilder: (_, index) =>
                      PlayableAnimeCard(anime: anime[index]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final images = find.byType(AppImage);
    expect(images, findsNWidgets(2));
    expect(
      tester.getTopLeft(images.first).dy,
      tester.getTopLeft(images.last).dy,
    );
    expect(tester.getSize(images.first), tester.getSize(images.last));
    expect(
      tester.getTopLeft(find.text(anime.first.title)).dy,
      tester.getTopLeft(find.text(anime.last.title)).dy,
    );
    expect(
      tester.getTopLeft(find.text('ongoing')).dy,
      tester.getTopLeft(find.text('completed')).dy,
    );
    final circle = find.byKey(const ValueKey('compact-save-circle')).first;
    expect(tester.getSize(circle), const Size(30, 30));
    expect(
      (tester.widget<Container>(circle).decoration! as BoxDecoration).color,
      AppColors.primary,
    );
    await tester.tap(find.byTooltip('Save Short'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove Short from Saved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('latest thumbnail alignment survives different title lengths', (
    tester,
  ) async {
    const episodes = [
      Episode(
        id: 1,
        seasonId: 1,
        animeId: 1,
        seasonNumber: 1,
        number: 1,
        title: 'Short',
      ),
      Episode(
        id: 2,
        seasonId: 1,
        animeId: 1,
        seasonNumber: 1,
        number: 2,
        title: 'A considerably longer title requiring a second line',
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: TwoColumnGrid(
                aspectRatio: 16 / 9,
                captionHeight: 58,
                itemCount: 2,
                itemBuilder: (_, index) =>
                    LatestEpisodeCard(episode: episodes[index]),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final images = find.byType(AppImage);
    expect(tester.getSize(images.first), tester.getSize(images.last));
    expect(
      tester.getTopLeft(find.text(episodes.first.title)).dy,
      tester.getTopLeft(find.text(episodes.last.title)).dy,
    );
    expect(tester.takeException(), isNull);
  });
}
