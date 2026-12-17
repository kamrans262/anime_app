import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/layout/page_controls.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/layout/two_column_grid.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/saved_content_notice.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/presentation/widgets/latest_episode_card.dart';

class LatestScreen extends ConsumerStatefulWidget {
  const LatestScreen({super.key});
  @override
  ConsumerState<LatestScreen> createState() => _LatestScreenState();
}

class _LatestScreenState extends ConsumerState<LatestScreen> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final provider = latestPageProvider(_page);
    return TabContent(
      storageKey: 'latest-$_page',
      onRefresh: () async {
        try {
          final repo = await ref.read(catalogRepositoryProvider.future);
          await repo.latest(page: _page, refresh: true);
        } catch (_) {
          if (context.mounted) {
            AppFeedback.showMessage(context, 'Unable to refresh episodes');
          }
        } finally {
          if (mounted) ref.invalidate(provider);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Latest episodes',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text('Newly published episodes'),
          const SizedBox(height: AppSpacing.lg),
          AsyncContent(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            builder: (result) => Column(
              children: [
                if (result.stale) const SavedContentNotice(),
                if (result.value.items.isEmpty)
                  const AppStateView(
                    state: AppViewState.empty,
                    title: 'No episodes yet',
                  )
                else
                  TwoColumnGrid(
                    aspectRatio: AppSizes.videoRatio,
                    captionHeight: 58,
                    itemCount: result.value.items.length,
                    itemBuilder: (_, index) =>
                        LatestEpisodeCard(episode: result.value.items[index]),
                  ),
                PageControls(
                  current: _page,
                  last: result.value.last,
                  onChanged: (page) => setState(() => _page = page),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
