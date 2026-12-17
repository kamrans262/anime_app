import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cached_query.dart';
import '../../../core/network/json_contract.dart';
import '../domain/catalog_models.dart';
import 'catalog_providers.dart';

final class CatalogPageState {
  const CatalogPageState({
    required this.items,
    required this.page,
    required this.hasMore,
    this.stale = false,
    this.loadingMore = false,
    this.moreError,
  });
  final List<Anime> items;
  final int page;
  final bool hasMore, stale, loadingMore;
  final Object? moreError;
}

final catalogPagesProvider = AsyncNotifierProvider.autoDispose
    .family<CatalogPages, CatalogPageState, CatalogFilter>(
      CatalogPages.new,
      retry: (_, error) => null,
    );

class CatalogPages extends AsyncNotifier<CatalogPageState> {
  CatalogPages(this.filter);
  final CatalogFilter filter;
  int _generation = 0;
  CancelToken? _active;
  CancelToken _nextRequest() {
    _active?.cancel();
    return _active = CancelToken();
  }

  @override
  Future<CatalogPageState> build() async {
    _generation++;
    final token = _nextRequest();
    ref.onDispose(() => _active?.cancel());
    final repo = await ref.watch(catalogRepositoryProvider.future);
    return _state(await repo.animes(filter, cancelToken: token));
  }

  CatalogPageState _state(CachedValue<Page<Anime>> result) => CatalogPageState(
    items: result.value.items,
    page: result.value.current,
    hasMore: result.value.hasMore,
    stale: result.stale,
  );

  Future<void> refresh() async {
    final generation = ++_generation;
    final token = _nextRequest();
    final old = state.asData?.value;
    if (old == null) {
      state = const AsyncLoading();
    } else {
      state = AsyncData(
        CatalogPageState(
          items: old.items,
          page: old.page,
          hasMore: old.hasMore,
          stale: old.stale,
          loadingMore: true,
        ),
      );
    }
    final result = await AsyncValue.guard(
      () async => _state(
        await (await ref.read(catalogRepositoryProvider.future))
            .animes(filter, refresh: true, cancelToken: token),
      ),
    );
    if (ref.mounted && generation == _generation) {
      state = result.hasError && old != null
          ? AsyncData(
              CatalogPageState(
                items: old.items,
                page: old.page,
                hasMore: old.hasMore,
                stale: old.stale,
                moreError: result.error,
              ),
            )
          : result;
    }
  }

  Future<void> loadMore() async {
    final old = state.asData?.value;
    if (old == null || old.loadingMore || !old.hasMore) return;
    final generation = _generation;
    final token = _nextRequest();
    state = AsyncData(
      CatalogPageState(
        items: old.items,
        page: old.page,
        hasMore: old.hasMore,
        stale: old.stale,
        loadingMore: true,
      ),
    );
    try {
      final next = await (await ref.read(catalogRepositoryProvider.future))
          .animes(filter, page: old.page + 1, cancelToken: token);
      if (!ref.mounted || generation != _generation) return;
      final items = {
        for (final item in old.items) item.id: item,
        for (final item in next.value.items) item.id: item,
      };
      state = AsyncData(
        CatalogPageState(
          items: List.unmodifiable(items.values),
          page: next.value.current,
          hasMore: next.value.hasMore,
          stale: old.stale || next.stale,
        ),
      );
    } catch (error) {
      if (ref.mounted && generation == _generation) {
        state = AsyncData(
          CatalogPageState(
            items: old.items,
            page: old.page,
            hasMore: old.hasMore,
            stale: old.stale,
            moreError: error,
          ),
        );
      }
    }
  }
}
