import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/inputs/app_filter_chip.dart';
import '../../../../shared/widgets/layout/section_header.dart';
import '../../../../shared/widgets/states/async_content.dart';
import '../../../../shared/widgets/states/app_state_view.dart';
import '../../../../shared/widgets/states/saved_content_notice.dart';
import '../../../catalog/application/catalog_providers.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../../catalog/presentation/widgets/episode_card.dart';

class SeasonEpisodes extends ConsumerStatefulWidget {
  const SeasonEpisodes({super.key, required this.seasons});
  final List<Season> seasons;
  @override
  ConsumerState<SeasonEpisodes> createState() => _SeasonEpisodesState();
}

class _SeasonEpisodesState extends ConsumerState<SeasonEpisodes> {
  int? _seasonId;
  int _page = 1;
  @override
  Widget build(BuildContext context) {
    final seasons = widget.seasons;
    if (seasons.isEmpty) {
      return const AppStateView(
        state: AppViewState.empty,
        title: 'No seasons published',
      );
    }
    final season =
        seasons.where((s) => s.id == _seasonId).firstOrNull ?? seasons.first;
    final provider = episodePageProvider((season.id, _page));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Seasons'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final item in seasons)
              AppFilterChip(
                label: 'Season ${item.number}',
                selected: season.id == item.id,
                onSelected: (_) => setState(() {
                  _seasonId = item.id;
                  _page = 1;
                }),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(season.title, style: Theme.of(context).textTheme.titleLarge),
        if (season.description?.trim().isNotEmpty == true)
          Text(
            season.description!,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        const SectionHeader(title: 'Episodes'),
        AsyncContent(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (result) => Column(
            children: [
              if (result.stale) const SavedContentNotice(),
              if (result.value.items.isEmpty)
                const AppStateView(
                  state: AppViewState.empty,
                  title: 'No published episodes',
                ),
              for (final episode in result.value.items)
                EpisodeCard(
                  title: episode.title,
                  subtitle: 'Episode ${episode.number}',
                  imageUrl: episode.thumbnailUrl,
                  onTap: () => context.push(AppRoutes.episode(episode.id)),
                ),
              if (result.value.last > 1)
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    AppButton(
                      label: 'Previous',
                      variant: AppButtonVariant.outlined,
                      onPressed: _page > 1
                          ? () => setState(() => _page--)
                          : null,
                    ),
                    Text('$_page / ${result.value.last}'),
                    AppButton(
                      label: 'Next',
                      onPressed: result.value.hasMore
                          ? () => setState(() => _page++)
                          : null,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
