import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/inputs/app_filter_chip.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/saved_content_notice.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/widgets/season_card.dart';
import '../domain/schedule_day.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});
  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  String? _day;
  Future<void> _refresh() async {
    try {
      final repo = await ref.read(catalogRepositoryProvider.future);
      await repo.schedule(refresh: true);
    } catch (_) {
      if (mounted) {
        AppFeedback.showMessage(context, 'Unable to refresh schedule');
      }
    } finally {
      if (mounted) ref.invalidate(scheduleProvider);
    }
  }

  @override
  Widget build(BuildContext context) => TabContent(
    storageKey: 'schedule',
    onRefresh: _refresh,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Schedule'),
        const Text('Weekly releases · times shown in their published timezone'),
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final day in <String?>[null, ...ScheduleDay.days])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppFilterChip(
                    label: day ?? 'All days',
                    selected: _day == day,
                    onSelected: (_) => setState(() => _day = day),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AsyncContent(
          value: ref.watch(scheduleProvider),
          onRetry: () => ref.invalidate(scheduleProvider),
          builder: (result) {
            final groups = <String, List<Season>>{};
            for (final season in result.value) {
              final day =
                  ScheduleDay.normalize(season.schedule?.day) ??
                  'Other releases';
              if (_day == null || day == _day) (groups[day] ??= []).add(season);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (result.stale) const SavedContentNotice(),
                if (groups.isEmpty)
                  const AppStateView(
                    state: AppViewState.empty,
                    title: 'No scheduled releases',
                  ),
                for (final day in [...ScheduleDay.days, 'Other releases'])
                  if (groups.containsKey(day)) ...[
                    SectionHeader(title: day),
                    for (final season in groups[day]!)
                      SeasonCard(
                        title: season.title,
                        subtitle: ScheduleDay.timeLabel(
                          season.schedule?.time,
                          season.schedule?.timezone,
                        ),
                        posterUrl: season.posterUrl,
                        onTap: () =>
                            context.push(AppRoutes.anime(season.animeId)),
                      ),
                  ],
              ],
            );
          },
        ),
      ],
    ),
  );
}
