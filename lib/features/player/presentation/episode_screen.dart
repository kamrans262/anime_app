import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../auth/application/auth_controller.dart';
import '../../anime_details/presentation/widgets/anime_member_controls.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/widgets/playable_anime_card.dart';
import '../../library/presentation/widgets/local_save_button.dart';
import '../application/watch_catalog.dart';
import '../domain/player_policy.dart';
import 'widgets/episode_picker.dart';
import 'widgets/official_player.dart';
import 'widgets/watch_progress.dart';

class EpisodeRouteScreen extends ConsumerWidget {
  const EpisodeRouteScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    verticalPadding: AppSpacing.sm,
    maxWidth: 900,
    header: AppBar(
      title: const Text('Now playing'),
      actions: [
        IconButton(
          tooltip: 'Watch progress',
          icon: const Icon(Icons.history),
          onPressed: () {
            if (ref.read(memberScopeProvider) == null) {
              context.pushReplacement(
                AppRoutes.loginFor(AppRoutes.episode(id)),
              );
              return;
            }
            showModalBottomSheet<void>(
              context: context,
              builder: (_) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: SingleChildScrollView(
                    child: WatchProgress(episodeId: id),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    ),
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
    final anime = ref
        .watch(animeDetailsProvider(episode.animeId))
        .asData
        ?.value
        .value;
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
              : _SourceSelection(
                  sources: sources,
                  thumbnail: episode.thumbnailUrl,
                ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: Text(
                anime?.title ?? episode.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            if (anime != null) LocalSaveButton(anime: anime),
            if (ref.watch(memberScopeProvider) != null)
              IconButton(
                tooltip: 'Account anime options',
                icon: const Icon(Icons.more_vert),
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  builder: (_) => SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: SingleChildScrollView(
                        child: AnimeMemberControls(animeId: episode.animeId),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        EpisodePicker(episode: episode),
        const SizedBox(height: AppSpacing.xl),
        const Divider(),
        _RelatedAnime(animeId: episode.animeId),
      ],
    );
  }
}

class _SourceSelection extends StatefulWidget {
  const _SourceSelection({required this.sources, this.thumbnail});
  final List<VideoSource> sources;
  final String? thumbnail;
  @override
  State<_SourceSelection> createState() => _SourceSelectionState();
}

class _SourceSelectionState extends State<_SourceSelection> {
  int? _selected;
  int _reload = 0;
  @override
  Widget build(BuildContext context) {
    final sources = widget.sources;
    final source =
        sources.where((s) => s.id == _selected).firstOrNull ?? sources.first;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          OfficialPlayer(
            key: ValueKey((source.embed, _reload)),
            source: source,
            thumbnailUrl: widget.thumbnail,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                const Icon(
                  Icons.play_circle_outline,
                  size: 18,
                  color: AppColors.highlight,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    PlayerPolicy.label(source),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                if (sources.length > 1)
                  PopupMenuButton<int>(
                    tooltip: 'Video source',
                    initialValue: source.id,
                    icon: const Icon(Icons.dns_outlined),
                    onSelected: (id) => setState(() => _selected = id),
                    itemBuilder: (_) => [
                      for (final item in sources)
                        PopupMenuItem(
                          value: item.id,
                          child: Text(PlayerPolicy.label(item)),
                        ),
                    ],
                  ),
                IconButton(
                  tooltip: 'Reload player',
                  onPressed: () => setState(() => _reload++),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RelatedAnime extends ConsumerWidget {
  const _RelatedAnime({required this.animeId});
  final int animeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncContent(
    value: ref.watch(relatedAnimeProvider(animeId)),
    onRetry: () => ref.invalidate(relatedAnimeProvider(animeId)),
    builder: (related) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          related.genreMatched ? 'Related' : 'More to explore',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        if (related.items.isEmpty)
          const Text('No other anime available')
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - AppSpacing.md) / 2;
              final scale = MediaQuery.textScalerOf(context)
                  .scale(1)
                  .clamp(1.0, 3.0)
                  .toDouble();
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.lg,
                  mainAxisExtent: width / AppSizes.posterRatio + 68 * scale,
                ),
                itemCount: related.items.length,
                itemBuilder: (context, index) {
                  final item = related.items[index];
                  return PlayableAnimeCard(anime: item);
                },
              );
            },
          ),
      ],
    ),
  );
}
