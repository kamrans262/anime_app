import 'dart:async';

import 'package:anime_app/core/cache/cached_query.dart';
import 'package:anime_app/core/cache/public_cache.dart';
import 'package:anime_app/core/network/api_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fresh cache avoids duplicate network work; transient errors allow stale data', () async {
    var now = DateTime.utc(2026);
    final cache = MemoryPublicCache();
    final query = CachedQuery(cache, now: () => now);
    var calls = 0;
    Future<Object?> fetch() async {
      calls++;
      return 'value';
    }

    String parse(Object? raw) => raw as String;
    const ttl = Duration(minutes: 2);
    expect((await query.get('key', ttl, fetch, parse)).fromCache, isFalse);
    expect((await query.get('key', ttl, fetch, parse)).fromCache, isTrue);
    expect(calls, 1);
    now = now.add(const Duration(minutes: 3));
    final fallback = await query.get(
      'key',
      ttl,
      () async => throw const ApiFailure(FailureKind.offline, 'offline'),
      parse,
    );
    expect(fallback.stale, isTrue);
    expect(fallback.value, 'value');
    await expectLater(
      query.get(
        'key',
        ttl,
        () async => throw const ApiFailure(FailureKind.missing, 'removed'),
        parse,
      ),
      throwsA(isA<ApiFailure>()),
    );
    expect(await cache.read('key'), isNull);
  });
  test('simultaneous reads share a single request', () async {
    final query = CachedQuery(MemoryPublicCache());
    final gate = Completer<Object?>();
    var calls = 0;
    Future<Object?> fetch() {
      calls++;
      return gate.future;
    }

    String parse(Object? raw) => raw as String;
    final a = query.get('key', const Duration(minutes: 1), fetch, parse);
    final b = query.get('key', const Duration(minutes: 1), fetch, parse);
    await Future<void>.delayed(Duration.zero);
    expect(calls, 1);
    gate.complete('ok');
    expect((await a).value, 'ok');
    expect((await b).value, 'ok');
  });
}
