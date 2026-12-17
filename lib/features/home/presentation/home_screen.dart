import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/cache/cached_query.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/two_column_grid.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/saved_content_notice.dart';
import '../../../shared/widgets/states/app_skeleton.dart';
import '../../../shared/widgets/states/app_skeleton_pulse.dart';
import '../../auth/application/auth_controller.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/widgets/playable_anime_card.dart';
import '../../catalog/presentation/widgets/latest_episode_card.dart';
import '../../catalog/presentation/widgets/episode_card.dart';
import '../../library/application/library_providers.dart';
import 'widgets/featured_slider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(homeProvider);
    final cached = ref.watch(cachedHomeProvider).asData?.value;
    // Never surface a cached snapshot after an authoritative removal or contract failure.
    final value = live.asData?.value ?? (live.isLoading ? cached : null);
    return TabContent(
      storageKey: 'home',
      onRefresh: () async {
        try {
          final repo = await ref.read(catalogRepositoryProvider.future);
          await repo.home(refresh: true);
        } catch (_) {
          if (context.mounted) {
            AppFeedback.showMessage(context, 'Unable to refresh content');
          }
        } finally {
          if (context.mounted) {
            ref.invalidate(homeProvider);
            ref.invalidate(cachedHomeProvider);
          }
        }
      },
      child: value != null
          ? _HomeContent(feed: value)
          : live.isLoading
          ? const AppSkeletonPulse(
              child: Column(
                children: [
                  AppSkeleton(aspectRatio: AppSizes.videoRatio),
                  SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(child: AppSkeleton()),
                      SizedBox(width: AppSpacing.md),
                      Expanded(child: AppSkeleton()),
                    ],
                  ),
                ],
              ),
            )
          : AsyncContent(
              value: live,
              builder: (feed) => _HomeContent(feed: feed),
              onRetry: () => ref.invalidate(homeProvider),
            ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.feed});
  final CachedValue<HomeFeed> feed;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = feed.value;
    final history = ref.watch(memberScopeProvider) == null
        ? null
        : ref.watch(historyProvider)?.asData?.value;
    final resume =
        history?.items.where((item) => !item.completed).take(6).toList() ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (feed.stale) const SavedContentNotice(),
        if (data.featured.isNotEmpty || data.recent.isNotEmpty)
          FeaturedSlider(
            seasons: data.featured,
            recent: data.recent.take(6).toList(),
          ),
        if (resume.isNotEmpty) ...[
          SectionHeader(
            title: 'Continue watching',
            actionLabel: 'History',
            onAction: () => context.push(AppRoutes.accountLibrary),
          ),
          for (final item in resume)
            EpisodeCard(
              title: item.animeTitle,
              subtitle: 'Episode ${item.episodeNumber}',
              imageUrl: item.thumbnailUrl,
              progress: item.progress,
              onTap: () => context.push(AppRoutes.episode(item.episodeId)),
            ),
        ],
        SectionHeader(
          title: 'Latest episodes',
          actionLabel: 'See all',
          onAction: () => context.go(AppRoutes.latest),
        ),
        if (data.latest.isNotEmpty)
          TwoColumnGrid(
            aspectRatio: AppSizes.videoRatio,
            captionHeight: 58,
            itemCount: data.latest.take(6).length,
            itemBuilder: (_, index) =>
                LatestEpisodeCard(episode: data.latest[index]),
          ),
        if (data.latest.isEmpty)
          const AppStateView(
            state: AppViewState.empty,
            title: 'No episodes yet',
          ),
        SectionHeader(
          title: 'Recently added',
          actionLabel: 'Explore',
          onAction: () => context.go(AppRoutes.explore),
        ),
        if (data.recent.isNotEmpty)
          TwoColumnGrid(
            itemCount: data.recent.length,
            itemBuilder: (_, index) =>
                PlayableAnimeCard(anime: data.recent[index]),
          )
        else
          const AppStateView(
            state: AppViewState.empty,
            title: 'No recent additions',
          ),
      ],
    );
  }
}
