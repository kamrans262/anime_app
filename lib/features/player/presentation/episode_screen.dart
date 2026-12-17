import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/inputs/app_filter_chip.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../application/episode_navigation.dart';
import '../domain/player_policy.dart';
import 'widgets/official_player.dart';
import 'widgets/watch_progress.dart';

class EpisodeRouteScreen extends ConsumerWidget {
  const EpisodeRouteScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppHeader(title: 'Watch episode'),
    body: AsyncContent(
      value: ref.watch(episodeProvider(id)),
      onRetry: () => ref.invalidate(episodeProvider(id)),
      builder: (result) =>
          _EpisodeContent(key: ValueKey(id), episode: result.value),
    ),
  );
}

class _EpisodeContent extends ConsumerWidget {
  const _EpisodeContent({super.key, required this.episode});
  final Episode episode;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sourceProvider = sourcesProvider(episode.id);
    final neighbors = ref.watch(episodeNeighborsProvider(episode.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AsyncContent(
          value: ref.watch(sourceProvider),
          onRetry: () => ref.invalidate(sourceProvider),
          builder: (sources) => sources.isEmpty
              ? const AppStateView(
                  state: AppViewState.empty,
                  title: 'No playback source available',
                  message: 'Only approved video sources are shown.',
                )
              : _SourceSelection(sources: sources),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(episode.title, style: Theme.of(context).textTheme.headlineSmall),
        Text('Season ${episode.seasonNumber} · Episode ${episode.number}'),
        if (episode.description?.trim().isNotEmpty == true) ...[
          const SizedBox(height: AppSpacing.md),
          Text(episode.description!),
        ],
        const SizedBox(height: AppSpacing.md),
        neighbors.when(
          data: (value) => Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'Previous episode',
                variant: AppButtonVariant.outlined,
                onPressed: value.previous == null
                    ? null
                    : () => context.pushReplacement(
                        AppRoutes.episode(value.previous!.id),
                      ),
              ),
              AppButton(
                label: 'Next episode',
                onPressed: value.next == null
                    ? null
                    : () => context.pushReplacement(
                        AppRoutes.episode(value.next!.id),
                      ),
              ),
            ],
          ),
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => TextButton(
            onPressed: () =>
                ref.invalidate(episodeNeighborsProvider(episode.id)),
            child: const Text('Retry episode navigation'),
          ),
        ),
        AppButton(
          label: 'All episodes',
          variant: AppButtonVariant.text,
          onPressed: () =>
              context.pushReplacement(AppRoutes.anime(episode.animeId)),
        ),
        const SectionHeader(title: 'Watch progress'),
        WatchProgress(episodeId: episode.id),
      ],
    );
  }
}

class _SourceSelection extends StatefulWidget {
  const _SourceSelection({required this.sources});
  final List<VideoSource> sources;
  @override
  State<_SourceSelection> createState() => _SourceSelectionState();
}

class _SourceSelectionState extends State<_SourceSelection> {
  int? _selected;
  @override
  Widget build(BuildContext context) {
    final sources = widget.sources;
    final source =
        sources.where((s) => s.id == _selected).firstOrNull ?? sources.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OfficialPlayer(key: ValueKey(source.embed), source: source),
        const SectionHeader(title: 'Video servers'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final item in sources)
              AppFilterChip(
                label: PlayerPolicy.label(item),
                selected: source.id == item.id,
                onSelected: (_) => setState(() => _selected = item.id),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Playing via ${PlayerPolicy.providerLabel(source)}. Video quality, captions and fullscreen depend on the provider.',
        ),
      ],
    );
  }
}
