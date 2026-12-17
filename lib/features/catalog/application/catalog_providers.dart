import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cached_query.dart';
import '../../../core/cache/public_cache.dart';
import '../../../core/network/api_gateway.dart';
import '../data/catalog_repository.dart';
import '../domain/catalog_models.dart';

final catalogRepositoryProvider = FutureProvider<CatalogRepository>((
  ref,
) async {
  final api = ref.watch(apiGatewayProvider);
  final cache = await ref.watch(publicCacheProvider.future);
  return CatalogRepository(api, CachedQuery(cache));
}, retry: (_, error) => null);

final homeProvider = FutureProvider.autoDispose<CachedValue<HomeFeed>>(
  (ref) async => (await ref.watch(catalogRepositoryProvider.future)).home(),
  retry: (_, error) => null,
);
final genresProvider = FutureProvider.autoDispose(
  (ref) async => (await ref.watch(catalogRepositoryProvider.future)).genres(),
  retry: (_, error) => null,
);
final scheduleProvider = FutureProvider.autoDispose(
  (ref) async => (await ref.watch(catalogRepositoryProvider.future)).schedule(),
  retry: (_, error) => null,
);
final animeDetailsProvider = FutureProvider.autoDispose.family(
  (ref, int id) async =>
      (await ref.watch(catalogRepositoryProvider.future)).anime(id),
  retry: (_, error) => null,
);
final seasonsProvider = FutureProvider.autoDispose.family(
  (ref, int id) async =>
      (await ref.watch(catalogRepositoryProvider.future)).seasons(id),
  retry: (_, error) => null,
);
final episodeProvider = FutureProvider.autoDispose.family(
  (ref, int id) async =>
      (await ref.watch(catalogRepositoryProvider.future)).episode(id),
  retry: (_, error) => null,
);
final sourcesProvider = FutureProvider.autoDispose
    .family<List<VideoSource>, int>((ref, id) async {
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      return (await ref.watch(catalogRepositoryProvider.future))
          .sources(id, cancelToken: cancel);
    }, retry: (_, error) => null);

final cachedHomeProvider = FutureProvider.autoDispose<CachedValue<HomeFeed>?>(
  (ref) async =>
      (await ref.watch(catalogRepositoryProvider.future)).cachedHome(),
  retry: (_, error) => null,
);
final latestPageProvider = FutureProvider.autoDispose.family(
  (ref, int page) async =>
      (await ref.watch(catalogRepositoryProvider.future)).latest(page: page),
  retry: (_, error) => null,
);
final seasonDetailsProvider = FutureProvider.autoDispose.family(
  (ref, int id) async =>
      (await ref.watch(catalogRepositoryProvider.future)).season(id),
  retry: (_, error) => null,
);
final episodePageProvider = FutureProvider.autoDispose.family(
  (ref, (int, int) key) async =>
      (await ref.watch(catalogRepositoryProvider.future))
          .episodes(key.$1, page: key.$2),
  retry: (_, error) => null,
);
