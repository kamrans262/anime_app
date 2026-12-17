import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/json_contract.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';

/// The server orders episodes descending; display ascending without fetching
/// every page. Locate the active episode with a bounded binary search.
Future<int?> locateEpisodeIndex(
  Episode target,
  Future<Page<Episode>> Function(int) fetch,
) async {
  final first = await fetch(1);
  var low = 1;
  var high = first.last;
  for (var attempt = 0; low <= high && attempt < 24; attempt++) {
    final index = (low + high) ~/ 2;
    final page = index == 1 ? first : await fetch(index);
    final items = page.items;
    if (items.isEmpty) return null;
    final local = items.indexWhere((item) => item.id == target.id);
    if (local >= 0) return first.total - ((index - 1) * 20 + local) - 1;
    if (target.number > items.first.number) {
      high = index - 1;
    } else if (target.number < items.last.number) {
      low = index + 1;
    } else {
      return null;
    }
  }
  return null;
}

final episodeRailIndexProvider = FutureProvider.autoDispose.family<int?, int>((
  ref,
  id,
) async {
  final target = (await ref.watch(episodeProvider(id).future)).value;
  final repo = await ref.watch(catalogRepositoryProvider.future);
  return locateEpisodeIndex(target, (page) async {
    if (!ref.mounted) throw StateError('Episode picker disposed');
    return (await repo.episodes(target.seasonId, page: page)).value;
  });
}, retry: (_, error) => null);

final class RelatedCatalog {
  const RelatedCatalog(this.items, {required this.genreMatched});
  final List<Anime> items;
  final bool genreMatched;
}

final relatedAnimeProvider = FutureProvider.autoDispose
    .family<RelatedCatalog, int>((ref, id) async {
      final anime = (await ref.watch(animeDetailsProvider(id).future)).value;
      final repo = await ref.watch(catalogRepositoryProvider.future);
      final related = <int, Anime>{};
      for (final genre in anime.genres.take(2)) {
        if (!ref.mounted) throw StateError('Related catalog disposed');
        final page = await repo.animes(CatalogFilter(genre: genre.slug));
        for (final item in page.value.items) {
          if (item.id != id) related[item.id] = item;
        }
        if (related.length >= 6) break;
      }
      if (related.isNotEmpty) {
        return RelatedCatalog(
          related.values.take(6).toList(),
          genreMatched: true,
        );
      }
      if (!ref.mounted) throw StateError('Related catalog disposed');
      final page = await repo.animes(const CatalogFilter());
      return RelatedCatalog(
        page.value.items.where((item) => item.id != id).take(6).toList(),
        genreMatched: false,
      );
    }, retry: (_, error) => null);
