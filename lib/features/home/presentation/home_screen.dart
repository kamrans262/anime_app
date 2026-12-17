import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/cache/cached_query.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/media/app_image.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/widgets/episode_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(homeProvider);
    final cached = ref.watch(cachedHomeProvider).asData?.value;
    final value = live.asData?.value ?? cached;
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
          : AsyncContent(
              value: live,
              builder: (feed) => _HomeContent(feed: feed),
              onRetry: () => ref.invalidate(homeProvider),
            ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.feed});
  final CachedValue<HomeFeed> feed;
  @override
  Widget build(BuildContext context) {
    final data = feed.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (feed.stale) const Text('Showing saved content. Pull to refresh.'),
        if (data.featured.isNotEmpty) ...[
          InkWell(
            onTap: () =>
                context.push(AppRoutes.anime(data.featured.first.animeId)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage(
                  url: data.featured.first.bannerUrl,
                  aspectRatio: AppSizes.videoRatio,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  data.featured.first.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        SectionHeader(
          title: 'Latest episodes',
          actionLabel: 'Explore',
          onAction: () => context.go(AppRoutes.explore),
        ),
        for (final episode in data.latest.take(6))
          EpisodeCard(
            title: episode.title,
            imageUrl: episode.thumbnailUrl,
            onTap: () => context.push(AppRoutes.episode(episode.id)),
          ),
        if (data.latest.isEmpty)
          const AppStateView(
            state: AppViewState.empty,
            title: 'No episodes yet',
          ),
        const SectionHeader(title: 'Recently added'),
        for (final anime in data.recent.take(6))
          ListTile(
            title: Text(anime.title),
            subtitle: Text(anime.status),
            onTap: () => context.push(AppRoutes.anime(anime.id)),
          ),
      ],
    );
  }
}
