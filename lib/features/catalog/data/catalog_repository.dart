import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/cache/cached_query.dart';
import '../../../core/network/api_gateway.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/json_contract.dart';
import '../domain/catalog_models.dart';

final class CatalogRepository {
  CatalogRepository(this._api, this._cache);
  final ApiGateway _api;
  final CachedQuery _cache;

  Future<CachedValue<T>> _read<T>(
    String path,
    Duration ttl,
    T Function(Object?) parse, {
    Json? query,
    bool refresh = false,
  }) => _cache.get(
    '$path|${jsonEncode(query ?? {})}',
    ttl,
    () => _api.request(path, query: query),
    parse,
    refresh: refresh,
  );

  Future<CachedValue<HomeFeed>> home({bool refresh = false}) => _read(
    'home',
    const Duration(minutes: 2),
    HomeFeed.fromJson,
    refresh: refresh,
  );
  Future<CachedValue<List<Season>>> featured({bool refresh = false}) => _read(
    'featured',
    const Duration(minutes: 5),
    (j) => listOf(object(j)['data'], Season.fromJson),
    refresh: refresh,
  );
  Future<CachedValue<Page<Episode>>> latest({
    int page = 1,
    bool refresh = false,
  }) => _read(
    'latest',
    const Duration(minutes: 2),
    (j) => Page.fromJson(j, Episode.fromJson),
    query: {'page': page, 'per_page': 20},
    refresh: refresh,
  );
  Future<CachedValue<Page<Anime>>> animes(
    CatalogFilter filter, {
    int page = 1,
    bool refresh = false,
    CancelToken? cancelToken,
  }) async {
    // Typed queries may contain personal text; keep them out of persistent cache.
    if (filter.query.trim().isNotEmpty) {
      try {
        final raw = await _api.request(
          'animes',
          query: filter.toQuery(page),
          cancelToken: cancelToken,
        );
        return CachedValue(
          Page.fromJson(raw, Anime.fromJson),
          stale: false,
          fromCache: false,
        );
      } on FormatException {
        throw const ApiFailure(
          FailureKind.invalidResponse,
          'Unexpected search response.',
        );
      }
    }
    return _read(
      'animes',
      const Duration(minutes: 2),
      (j) => Page.fromJson(j, Anime.fromJson),
      query: filter.toQuery(page),
      refresh: refresh,
    );
  }

  Future<CachedValue<Anime>> anime(int id, {bool refresh = false}) => _read(
    'animes/$id',
    const Duration(minutes: 10),
    (j) => Anime.fromJson(envelope(j)),
    refresh: refresh,
  );
  Future<CachedValue<List<Season>>> seasons(int id, {bool refresh = false}) =>
      _read(
        'animes/$id/seasons',
        const Duration(minutes: 5),
        (j) => listOf(object(j)['data'], Season.fromJson),
        refresh: refresh,
      );
  Future<CachedValue<Season>> season(int id, {bool refresh = false}) => _read(
    'seasons/$id',
    const Duration(minutes: 5),
    (j) => Season.fromJson(envelope(j)),
    refresh: refresh,
  );
  Future<CachedValue<Page<Episode>>> episodes(
    int id, {
    int page = 1,
    bool refresh = false,
  }) => _read(
    'seasons/$id/episodes',
    const Duration(minutes: 2),
    (j) => Page.fromJson(j, Episode.fromJson),
    query: {'page': page, 'per_page': 20},
    refresh: refresh,
  );
  Future<CachedValue<Episode>> episode(int id, {bool refresh = false}) => _read(
    'episodes/$id',
    const Duration(minutes: 2),
    (j) => Episode.fromJson(envelope(j)),
    refresh: refresh,
  );
  Future<CachedValue<List<Season>>> schedule({bool refresh = false}) => _read(
    'schedule',
    const Duration(minutes: 5),
    (j) => listOf(object(j)['data'], Season.fromJson),
    refresh: refresh,
  );
  Future<CachedValue<List<NamedItem>>> genres({bool refresh = false}) => _read(
    'genres',
    const Duration(hours: 24),
    (j) => listOf(object(j)['data'], NamedItem.fromJson),
    refresh: refresh,
  );

  Future<void> invalidateAnime(int id) => _cache.cache.remove('animes/$id|{}');

  Future<CachedValue<HomeFeed>?> cachedHome() =>
      _cache.peek('home|{}', const Duration(minutes: 2), HomeFeed.fromJson);

  // Never persist or reuse video source responses.
  Future<List<VideoSource>> sources(int id, {CancelToken? cancelToken}) async {
    try {
      final raw = await _api.request(
        'episodes/$id/sources',
        cancelToken: cancelToken,
      );
      return listOf(object(raw)['data'], VideoSource.fromJson);
    } on FormatException {
      throw const ApiFailure(
        FailureKind.invalidResponse,
        'Unexpected video source response.',
      );
    }
  }
}
