import '../network/api_failure.dart';
import 'public_cache.dart';

final class CachedValue<T> {
  const CachedValue(this.value, {required this.stale, required this.fromCache});
  final T value;
  final bool stale;
  final bool fromCache;
}

/// Deduplicates identical public reads; stale data is returned only for transient failures.
final class CachedQuery {
  CachedQuery(this.cache, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final PublicCache cache;
  final DateTime Function() _now;
  final _pending = <String, Future<Object?>>{};

  /// Read-only snapshot for immediate rendering while the network provider refreshes.
  Future<CachedValue<T>?> peek<T>(
    String key,
    Duration ttl,
    T Function(Object?) parse,
  ) async {
    try {
      final entry = await cache.read(key);
      if (entry == null) return null;
      return CachedValue(
        parse(entry.value),
        stale: !entry.fresh(ttl, _now()),
        fromCache: true,
      );
    } catch (_) {
      await cache.remove(key).catchError((Object _) {});
      return null;
    }
  }

  Future<CachedValue<T>> get<T>(
    String key,
    Duration ttl,
    Future<Object?> Function() fetch,
    T Function(Object?) parse, {
    bool refresh = false,
  }) async {
    CacheEntry? entry;
    T? cached;
    try {
      entry = await cache.read(key);
      if (entry != null) cached = parse(entry.value);
    } catch (_) {
      entry = null;
      await cache.remove(key).catchError((Object _) {});
    }
    if (!refresh &&
        entry != null &&
        cached != null &&
        entry.fresh(ttl, _now())) {
      return CachedValue(cached, stale: false, fromCache: true);
    }
    try {
      final raw = await _pending.putIfAbsent(key, () async {
        try {
          return await fetch();
        } finally {
          _pending.remove(key);
        }
      });
      final result = parse(raw);
      await cache.write(key, CacheEntry(raw, _now())).catchError((Object _) {});
      return CachedValue(result, stale: false, fromCache: false);
    } on ApiFailure catch (failure) {
      if (cached != null && failure.canUseStale) {
        return CachedValue(cached, stale: true, fromCache: true);
      }
      if (failure.kind == FailureKind.missing ||
          failure.kind == FailureKind.forbidden) {
        await cache.remove(key).catchError((Object _) {});
      }
      rethrow;
    } on FormatException {
      throw const ApiFailure(
        FailureKind.invalidResponse,
        'Unexpected server response.',
      );
    }
  }
}
