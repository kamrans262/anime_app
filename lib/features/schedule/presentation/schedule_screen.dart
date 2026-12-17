import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/presentation/widgets/season_card.dart';

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => TabContent(
    storageKey: 'schedule',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Schedule'),
        AsyncContent(
          value: ref.watch(scheduleProvider),
          onRetry: () => ref.invalidate(scheduleProvider),
          builder: (result) => Column(
            children: [
              if (result.stale) const Text('Showing saved schedule'),
              if (result.value.isEmpty)
                const AppStateView(
                  state: AppViewState.empty,
                  title: 'No scheduled releases',
                ),
              for (final season in result.value)
                SeasonCard(
                  title: season.title,
                  subtitle: [
                    season.schedule?.day,
                    season.schedule?.time,
                    season.schedule?.timezone,
                  ].whereType<String>().join(' · '),
                  posterUrl: season.posterUrl,
                  onTap: () => context.push(AppRoutes.anime(season.animeId)),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
