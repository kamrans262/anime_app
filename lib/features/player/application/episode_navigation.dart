import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/json_contract.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';

final class EpisodeNeighbors {
  const EpisodeNeighbors({this.previous, this.next});
  final Episode? previous, next;
}

/// The API orders each season newest first. Binary search page ranges, not
/// every episode, and read boundary pages only when necessary.
Future<EpisodeNeighbors> locateNeighbors(
  Episode target,
  Future<Page<Episode>> Function(int page) fetch,
) async {
  final first = await fetch(1);
  final pages = <int, Page<Episode>>{1: first};
  Future<Page<Episode>> read(int index) async =>
      pages[index] ??= await fetch(index);
  var low = 1;
  var high = first.last;
  for (var attempt = 0; low <= high && attempt < 24; attempt++) {
    final pageNumber = (low + high) ~/ 2;
    final page = await read(pageNumber);
    final items = page.items;
    if (items.isEmpty) break;
    final index = items.indexWhere((e) => e.id == target.id);
    if (index >= 0) {
      final next = index > 0
          ? items[index - 1]
          : pageNumber > 1
          ? (await read(pageNumber - 1)).items.lastOrNull
          : null;
      final previous = index + 1 < items.length
          ? items[index + 1]
          : pageNumber < page.last
          ? (await read(pageNumber + 1)).items.firstOrNull
          : null;
      return EpisodeNeighbors(previous: previous, next: next);
    }
    if (target.number > items.first.number) {
      high = pageNumber - 1;
    } else if (target.number < items.last.number) {
      low = pageNumber + 1;
    } else {
      break;
    }
  }
  return const EpisodeNeighbors();
}

final episodeNeighborsProvider = FutureProvider.autoDispose
    .family<EpisodeNeighbors, int>((ref, id) async {
      final episode = (await ref.watch(episodeProvider(id).future)).value;
      final repository = await ref.watch(catalogRepositoryProvider.future);
      return locateNeighbors(episode, (page) async {
        if (!ref.mounted) throw StateError('Episode navigation disposed');
        return (await repository.episodes(episode.seasonId, page: page)).value;
      });
    }, retry: (_, error) => null);
