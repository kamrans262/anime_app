import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/member_gateway.dart';
import '../../../core/network/json_contract.dart';
import '../../catalog/domain/catalog_models.dart';
import '../domain/library_models.dart';

final libraryRepositoryProvider = Provider.autoDispose
    .family<LibraryRepository, Object>(
      (ref, scope) =>
          LibraryRepository(ref.watch(memberGatewayProvider(scope))),
    );

final class LibraryRepository {
  const LibraryRepository(this._api);
  final MemberGateway _api;
  Json _page(int page) => {'page': page, 'per_page': 20};
  Future<Page<Anime>> bookmarks({int page = 1}) async => Page.fromJson(
    await _api.request('bookmarks', query: _page(page)),
    Anime.fromJson,
  );
  Future<Page<Anime>> follows({int page = 1}) async => Page.fromJson(
    await _api.request('follows', query: _page(page)),
    Anime.fromJson,
  );
  Future<Page<WatchEntry>> history({int page = 1}) async => Page.fromJson(
    await _api.request('watch-history', query: _page(page)),
    WatchEntry.fromJson,
  );
  Future<AnimeMemberState> myState(int id) async => AnimeMemberState.fromJson(
    envelope(await _api.request('animes/$id/my-state')),
  );
  Future<void> bookmark(int id, bool enabled) async {
    await _api.request('bookmarks/$id', method: enabled ? 'PUT' : 'DELETE');
  }

  Future<void> follow(int id, bool enabled) async {
    await _api.request('animes/$id/follow', method: enabled ? 'PUT' : 'DELETE');
  }

  Future<void> rate(int id, int? score) async {
    if (score != null && (score < 1 || score > 5)) {
      throw ArgumentError.value(score, 'score');
    }
    await _api.request(
      'animes/$id/rating',
      method: score == null ? 'DELETE' : 'PUT',
      body: score == null ? null : {'score': score},
    );
  }

  Future<void> progress(
    int episode, {
    required int position,
    int? duration,
    required bool completed,
  }) async {
    if (position < 0 ||
        position > 604800 ||
        (duration != null &&
            (duration < 1 || duration < position || duration > 604800))) {
      throw ArgumentError('Invalid playback progress.');
    }
    await _api.request(
      'watch-history/$episode',
      method: 'PUT',
      body: {
        'position_seconds': position,
        'duration_seconds': duration,
        'completed': completed,
      },
    );
  }

  Future<void> removeHistory(int episode) async {
    await _api.request('watch-history/$episode', method: 'DELETE');
  }
}
