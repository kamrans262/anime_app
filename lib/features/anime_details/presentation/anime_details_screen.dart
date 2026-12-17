import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/indicators/app_badge.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/media/app_image.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/saved_content_notice.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import 'widgets/anime_member_controls.dart';
import 'widgets/season_episodes.dart';

class AnimeRouteScreen extends ConsumerWidget {
  const AnimeRouteScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppHeader(title: 'Anime details'),
    body: AsyncContent(
      value: ref.watch(animeDetailsProvider(id)),
      onRetry: () => ref.invalidate(animeDetailsProvider(id)),
      builder: (result) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result.stale) const SavedContentNotice(),
          _AnimeOverview(anime: result.value),
          const SizedBox(height: AppSpacing.lg),
          AnimeMemberControls(animeId: id),
          const SizedBox(height: AppSpacing.lg),
          AsyncContent(
            value: ref.watch(seasonsProvider(id)),
            onRetry: () => ref.invalidate(seasonsProvider(id)),
            builder: (seasons) => seasons.value.isEmpty
                ? const AppStateView(
                    state: AppViewState.empty,
                    title: 'No seasons published',
                  )
                : SeasonEpisodes(key: ValueKey(id), seasons: seasons.value),
          ),
        ],
      ),
    ),
  );
}

class _AnimeOverview extends ConsumerStatefulWidget {
  const _AnimeOverview({required this.anime});
  final Anime anime;
  @override
  ConsumerState<_AnimeOverview> createState() => _AnimeOverviewState();
}

class _AnimeOverviewState extends ConsumerState<_AnimeOverview> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;
    final seasons =
        ref.watch(seasonsProvider(anime.id)).asData?.value.value ??
        const <Season>[];
    final banners = seasons.where((s) => s.bannerUrl?.isNotEmpty == true);
    final banner = banners.firstOrNull?.bannerUrl;
    final watch = seasons.where((s) => s.latestEpisodeId != null).firstOrNull;
    final rating = anime.rating;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(anime.title, style: Theme.of(context).textTheme.headlineMedium),
        if (anime.originalTitle?.isNotEmpty == true &&
            anime.originalTitle != anime.title)
          Text(
            anime.originalTitle!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppBadge(anime.status, accent: true),
            if (anime.type != null) AppBadge(anime.type!),
            if (anime.year != null) AppBadge('${anime.year}'),
          ],
        ),
        if (rating != null && rating.average != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.gold),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  '${rating.average!.toStringAsFixed(1)} / ${rating.scale} · ${rating.count} ratings',
                ),
              ),
            ],
          ),
        ],
        if (anime.studio != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text('Studio: ${anime.studio!.name}'),
        ],
        const SizedBox(height: AppSpacing.md),
        if (watch != null)
          AppButton(
            label: 'Latest episode',
            fullWidth: true,
            icon: const Icon(Icons.play_arrow_rounded),
            onPressed: () =>
                context.push(AppRoutes.episode(watch.latestEpisodeId!)),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (banner != null) ...[
          AppImage(url: banner, aspectRatio: AppSizes.videoRatio),
          const SizedBox(height: AppSpacing.lg),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            final poster = SizedBox(
              width: constraints.maxWidth >= 600 ? 180 : 120,
              child: AppImage(url: anime.posterUrl, semanticLabel: anime.title),
            );
            if (constraints.maxWidth < 400 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.4) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  poster,
                  const SizedBox(height: AppSpacing.md),
                  info,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                poster,
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: info),
              ],
            );
          },
        ),
        if (anime.genres.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [for (final genre in anime.genres) AppBadge(genre.name)],
          ),
        ],
        if (anime.description?.trim().isNotEmpty == true) ...[
          const SectionHeader(title: 'Synopsis'),
          Text(
            anime.description!,
            maxLines: _expanded ? null : 5,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
          AppButton(
            label: _expanded ? 'Show less' : 'Read more',
            variant: AppButtonVariant.text,
            onPressed: () => setState(() => _expanded = !_expanded),
          ),
        ],
      ],
    );
  }
}
