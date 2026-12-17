import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/animations/motion_entrance.dart';
import '../../../shared/widgets/inputs/app_search_bar.dart';
import '../../../shared/widgets/layout/adaptive_grid.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/saved_content_notice.dart';
import '../../../shared/widgets/states/app_skeleton.dart';
import '../../catalog/application/catalog_pagination.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/widgets/playable_anime_card.dart';
import 'widgets/catalog_filters.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});
  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  CatalogFilter _filter = const CatalogFilter();
  Timer? _debounce;
  bool _filtersVisible = false;

  void _search(String text) {
    _debounce?.cancel();
    _apply(
      CatalogFilter(
        query: text.trim(),
        genre: _filter.genre,
        status: _filter.status,
        type: _filter.type,
      ),
    );
  }

  void _apply(CatalogFilter value) {
    if (value == _filter) return;
    setState(() => _filter = value);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      _search(value);
    } else {
      _debounce = Timer(const Duration(milliseconds: 400), () {
        if (mounted) _search(value);
      });
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = catalogPagesProvider(_filter);
    final page = ref.watch(provider);
    final result = page.asData?.value;
    final hasFilters =
        _filter.genre != null || _filter.status != null || _filter.type != null;
    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: RefreshIndicator(
              onRefresh: () => ref.read(provider.notifier).refresh(),
              child: CustomScrollView(
                controller: _scroll,
                key: const PageStorageKey('explore'),
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Explore',
                          actionLabel: _filtersVisible
                              ? 'Hide filters'
                              : hasFilters
                              ? 'Filters •'
                              : 'Filters',
                          onAction: () => setState(
                            () => _filtersVisible = !_filtersVisible,
                          ),
                        ),
                        AppSearchBar(
                          controller: _query,
                          onSubmitted: _search,
                          onChanged: _onChanged,
                        ),
                        if (_filtersVisible)
                          CatalogFilters(filter: _filter, onChanged: _apply),
                        if (hasFilters)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: () =>
                                  _apply(CatalogFilter(query: _filter.query)),
                              child: const Text('Clear filters'),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.lg),
                        if (result?.stale == true) const SavedContentNotice(),
                      ],
                    ),
                  ),
                  if (result != null && result.items.isNotEmpty)
                    AdaptiveSliverGrid(
                      itemCount: result.items.length,
                      captionHeight: 64,
                      itemBuilder: (context, index) {
                        final anime = result.items[index];
                        return MotionEntrance(
                          key: ValueKey((_filter, anime.id)),
                          order: index,
                          child: PlayableAnimeCard(
                          anime: anime,
                          subtitle: [
                            anime.status,
                            if (anime.year != null) '${anime.year}',
                          ].join(' · '),
                        ),
                        );
                      },
                    )
                  else if (page.isLoading)
                    AdaptiveSliverGrid(
                      itemCount: 6,
                      itemBuilder: (_, _) => const AppSkeleton(),
                    )
                  else if (page.hasError)
                    SliverToBoxAdapter(
                      child: AppStateView(
                        state:
                            page.error is ApiFailure &&
                                (page.error as ApiFailure).kind ==
                                    FailureKind.offline
                            ? AppViewState.offline
                            : AppViewState.error,
                        title: 'Unable to load catalog',
                        message: page.error is ApiFailure
                            ? (page.error as ApiFailure).message
                            : 'Please try again.',
                        actionLabel: 'Retry',
                        onAction: () => ref.invalidate(provider),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: AppStateView(
                        state: AppViewState.empty,
                        title: 'No results',
                        message: 'Try another search or clear your filters.',
                        actionLabel: 'Reset search',
                        onAction: () {
                          _query.clear();
                          _debounce?.cancel();
                          _apply(const CatalogFilter());
                        },
                      ),
                    ),
                  if (result != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: Column(
                          children: [
                            if (result.moreError != null) ...[
                              const Text(
                                'Unable to update results. Please try again.',
                              ),
                              AppButton(
                                label: 'Retry refresh',
                                variant: AppButtonVariant.text,
                                onPressed: () =>
                                    ref.read(provider.notifier).refresh(),
                              ),
                            ],
                            if (result.hasMore)
                              AppButton(
                                label: 'Load more',
                                fullWidth: true,
                                isLoading: result.loadingMore,
                                onPressed: () =>
                                    ref.read(provider.notifier).loadMore(),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
