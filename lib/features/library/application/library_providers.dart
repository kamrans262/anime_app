import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/json_contract.dart';
import '../../auth/application/auth_controller.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../data/library_repository.dart';
import '../domain/library_models.dart';

final _bookmarks = FutureProvider.autoDispose.family<Page<Anime>, Object>(
  (ref, scope) => ref.watch(libraryRepositoryProvider(scope)).bookmarks(),
  retry: (_, error) => null,
);
final _follows = FutureProvider.autoDispose.family<Page<Anime>, Object>(
  (ref, scope) => ref.watch(libraryRepositoryProvider(scope)).follows(),
  retry: (_, error) => null,
);
final _history = FutureProvider.autoDispose.family<Page<WatchEntry>, Object>(
  (ref, scope) => ref.watch(libraryRepositoryProvider(scope)).history(),
  retry: (_, error) => null,
);

/// Wrappers switch provider identity on account changes and expose no previous user's data.
final bookmarksProvider = Provider.autoDispose<AsyncValue<Page<Anime>>?>((ref) {
  final scope = ref.watch(memberScopeProvider);
  return scope == null ? null : ref.watch(_bookmarks(scope));
});
final followsProvider = Provider.autoDispose<AsyncValue<Page<Anime>>?>((ref) {
  final scope = ref.watch(memberScopeProvider);
  return scope == null ? null : ref.watch(_follows(scope));
});
final historyProvider = Provider.autoDispose<AsyncValue<Page<WatchEntry>>?>((
  ref,
) {
  final scope = ref.watch(memberScopeProvider);
  return scope == null ? null : ref.watch(_history(scope));
});

final _animeMember = AsyncNotifierProvider.autoDispose
    .family<AnimeMemberController, AnimeMemberState, (Object, int)>(
      AnimeMemberController.new,
      retry: (_, error) => null,
    );
final animeMemberStateProvider = Provider.autoDispose
    .family<AsyncValue<AnimeMemberState>?, int>((ref, id) {
      final scope = ref.watch(memberScopeProvider);
      return scope == null ? null : ref.watch(_animeMember((scope, id)));
    });
final animeMemberActionsProvider = Provider.autoDispose
    .family<AnimeMemberController?, int>((ref, id) {
      final scope = ref.watch(memberScopeProvider);
      return scope == null
          ? null
          : ref.watch(_animeMember((scope, id)).notifier);
    });

class AnimeMemberController extends AsyncNotifier<AnimeMemberState> {
  AnimeMemberController(this.key);
  final (Object, int) key;
  int get id => key.$2;
  Object get scope => key.$1;
  bool _busy = false;
  int _generation = 0;
  @override
  Future<AnimeMemberState> build() {
    _generation++;
    return ref.watch(libraryRepositoryProvider(scope)).myState(id);
  }

  Future<void> _mutate(
    AnimeMemberState Function(AnimeMemberState) optimistic,
    Future<void> Function(LibraryRepository) request,
    Future<void> Function() invalidate,
  ) async {
    final old = state.asData?.value;
    if (old == null || _busy || ref.read(memberScopeProvider) != scope) return;
    _busy = true;
    final generation = _generation;
    final repository = ref.read(libraryRepositoryProvider(scope));
    state = AsyncData(optimistic(old));
    try {
      await request(repository);
      if (ref.mounted &&
          generation == _generation &&
          ref.read(memberScopeProvider) == scope) {
        await invalidate();
      }
    } catch (_) {
      if (ref.mounted && generation == _generation) state = AsyncData(old);
      rethrow;
    } finally {
      _busy = false;
    }
  }

  Future<void> bookmark(bool enabled) => _mutate(
    (old) => old.withBookmark(enabled),
    (repo) => repo.bookmark(id, enabled),
    () async {
      ref.invalidate(_bookmarks(scope));
    },
  );
  Future<void> follow(bool enabled) => _mutate(
    (old) => old.withFollow(enabled),
    (repo) => repo.follow(id, enabled),
    () async {
      ref.invalidate(_follows(scope));
    },
  );
  Future<void> rate(int? score) => _mutate(
    (old) => old.withRating(score),
    (repo) => repo.rate(id, score),
    () async {
      final repo = await ref.read(catalogRepositoryProvider.future);
      await repo.invalidateAnime(id);
      if (ref.mounted) ref.invalidate(animeDetailsProvider(id));
    },
  );
}

final libraryActionsProvider = Provider.autoDispose<LibraryActions?>((ref) {
  final scope = ref.watch(memberScopeProvider);
  if (scope == null) return null;
  return LibraryActions(ref.watch(libraryRepositoryProvider(scope)), () {
    if (ref.mounted) ref.invalidate(_history(scope));
  });
});

final class LibraryActions {
  const LibraryActions(this.repository, this._invalidateHistory);
  final LibraryRepository repository;
  final void Function() _invalidateHistory;
  Future<void> progress(
    int id, {
    required int position,
    int? duration,
    required bool completed,
  }) async {
    await repository.progress(
      id,
      position: position,
      duration: duration,
      completed: completed,
    );
    _invalidateHistory();
  }

  Future<void> removeHistory(int id) async {
    await repository.removeHistory(id);
    _invalidateHistory();
  }
}

final bookmarkRefreshProvider = Provider.autoDispose<void Function()?>((ref) {
  final scope = ref.watch(memberScopeProvider);
  if (scope == null) return null;
  return () => ref.invalidate(_bookmarks(scope));
});
