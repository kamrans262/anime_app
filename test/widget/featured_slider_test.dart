import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/home/presentation/widgets/featured_slider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'recently added carousel remains available without featured seasons',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: FeaturedSlider(
                seasons: [],
                recent: [
                  Anime(
                    id: 1,
                    title: 'New release',
                    slug: 'new-release',
                    status: 'ongoing',
                  ),
                ],
                autoPlay: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('RECENTLY ADDED'), findsOneWidget);
      expect(find.text('New release'), findsOneWidget);
      expect(find.text('Watch now'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  const seasons = [
    Season(
      id: 1,
      animeId: 1,
      animeTitle: 'First',
      number: 1,
      title: 'First featured title',
      status: 'ongoing',
      latestEpisodeId: 5,
    ),
    Season(
      id: 2,
      animeId: 2,
      animeTitle: 'Second',
      number: 1,
      title: 'Second featured title',
      status: 'ongoing',
    ),
  ];
  for (final size in const [Size(320, 640), Size(840, 900)]) {
    testWidgets('featured slider navigates at $size', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: FeaturedSlider(seasons: seasons, autoPlay: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 / 2'), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('Next featured anime'));
      await tester.tap(find.byTooltip('Next featured anime'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
