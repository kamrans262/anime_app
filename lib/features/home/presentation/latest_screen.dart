import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/saved_content_notice.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/presentation/widgets/episode_card.dart';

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
    return AppScaffold(
      header: const AppHeader(title: 'Latest episodes'),
      body: AsyncContent(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        builder: (result) => Column(
          children: [
            if (result.stale) const SavedContentNotice(),
            if (result.value.items.isEmpty)
              const AppStateView(
                state: AppViewState.empty,
                title: 'No episodes yet',
              ),
            for (final episode in result.value.items)
              EpisodeCard(
                title: episode.title,
                subtitle: 'Episode ${episode.number}',
                imageUrl: episode.thumbnailUrl,
                onTap: () => context.push(AppRoutes.episode(episode.id)),
              ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                AppButton(
                  label: 'Previous',
                  variant: AppButtonVariant.outlined,
                  onPressed: _page > 1 ? () => setState(() => _page--) : null,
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
    );
  }
}
