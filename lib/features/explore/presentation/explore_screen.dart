import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/inputs/app_search_bar.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../catalog/application/catalog_pagination.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/widgets/episode_card.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});
  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _query = TextEditingController();
  CatalogFilter _filter = const CatalogFilter();
  void _search(String text) =>
      setState(() => _filter = CatalogFilter(query: text.trim()));
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = catalogPagesProvider(_filter);
    final page = ref.watch(provider);
    return TabContent(
      storageKey: 'explore',
      onRefresh: () => ref.read(provider.notifier).refresh(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Explore'),
          AppSearchBar(
            controller: _query,
            onSubmitted: _search,
            onChanged: (value) {
              if (value.isEmpty) _search(value);
            },
          ),
          AsyncContent(
            value: page,
            onRetry: () => ref.invalidate(provider),
            builder: (result) => Column(
              children: [
                if (result.stale) const Text('Showing saved results'),
                if (result.items.isEmpty)
                  const AppStateView(
                    state: AppViewState.empty,
                    title: 'No results',
                  ),
                for (final item in result.items)
                  EpisodeCard(
                    title: item.title,
                    subtitle: item.status,
                    imageUrl: item.posterUrl,
                    onTap: () => context.push(AppRoutes.anime(item.id)),
                  ),
                if (result.moreError != null)
                  const Text('Unable to update results. Retry.'),
                if (result.hasMore)
                  AppButton(
                    label: 'Load more',
                    isLoading: result.loadingMore,
                    onPressed: () => ref.read(provider.notifier).loadMore(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
