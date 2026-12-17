import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/application/catalog_providers.dart';
import '../data/library_repository.dart';
import '../domain/library_models.dart';

final bookmarksProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(libraryRepositoryProvider).bookmarks(),
  retry: (_, error) => null,
);
final followsProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(libraryRepositoryProvider).follows(),
  retry: (_, error) => null,
);
final historyProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(libraryRepositoryProvider).history(),
  retry: (_, error) => null,
);

final animeMemberStateProvider = AsyncNotifierProvider.autoDispose
    .family<AnimeMemberController, AnimeMemberState, int>(
      AnimeMemberController.new,
      retry: (_, error) => null,
    );

class AnimeMemberController extends AsyncNotifier<AnimeMemberState> {
  AnimeMemberController(this.id);
  final int id;
  bool _busy = false;
  int _generation = 0;
  @override
  Future<AnimeMemberState> build() {
    _generation++;
    return ref.watch(libraryRepositoryProvider).myState(id);
  }

  Future<void> _mutate(
    AnimeMemberState Function(AnimeMemberState) optimistic,
    Future<void> Function(LibraryRepository) request,
    void Function() invalidate,
  ) async {
    final old = state.asData?.value;
    if (old == null || _busy) return;
    _busy = true;
    final generation = _generation;
    final repository = ref.read(libraryRepositoryProvider);
    state = AsyncData(optimistic(old));
    try {
      await request(repository);
      if (ref.mounted && generation == _generation) invalidate();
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
    () => ref.invalidate(bookmarksProvider),
  );
  Future<void> follow(bool enabled) => _mutate(
    (old) => old.withFollow(enabled),
    (repo) => repo.follow(id, enabled),
    () => ref.invalidate(followsProvider),
  );
  Future<void> rate(int? score) => _mutate(
    (old) => old.withRating(score),
    (repo) => repo.rate(id, score),
    () => ref.invalidate(animeDetailsProvider(id)),
  );
}
