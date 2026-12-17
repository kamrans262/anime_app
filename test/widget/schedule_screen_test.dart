import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/catalog/application/catalog_providers.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/schedule/presentation/schedule_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'weekday selection filters actual releases and retains timezone',
    (tester) async {
      const seasons = [
        Season(
          id: 1,
          animeId: 1,
          animeTitle: 'Fixture A',
          number: 1,
          title: 'Monday release',
          status: 'ongoing',
          schedule: ReleaseSchedule(
            day: 'Monday',
            time: '10:30:00',
            timezone: 'Asia/Shanghai',
          ),
        ),
        Season(
          id: 2,
          animeId: 2,
          animeTitle: 'Fixture B',
          number: 1,
          title: 'Tuesday release',
          status: 'ongoing',
          schedule: ReleaseSchedule(day: 'Tuesday'),
        ),
      ];
      final container = ProviderContainer(
        overrides: [
          scheduleProvider.overrideWith(
            (ref) async =>
                const CachedValue(seasons, stale: false, fromCache: false),
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const Scaffold(body: ScheduleScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Monday release'), findsOneWidget);
      expect(find.text('Tuesday release'), findsOneWidget);
      expect(find.text('10:30 · Asia/Shanghai'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilterChip, 'Monday'));
      await tester.pumpAndSettle();
      expect(find.text('Monday release'), findsOneWidget);
      expect(find.text('Tuesday release'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
