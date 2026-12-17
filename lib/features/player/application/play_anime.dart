import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/json_contract.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_models.dart';

/// Start at the earliest published episode of the earliest playable season.
Future<int?> firstPlayableEpisode(
  List<Season> seasons,
  Future<Page<Episode>> Function(int, int) fetch,
) async {
  final ordered = [...seasons]..sort((a, b) => a.number.compareTo(b.number));
  for (final season in ordered) {
    if (season.latestEpisodeId == null) continue;
    final first = await fetch(season.id, 1);
    final last = first.last > 1 ? await fetch(season.id, first.last) : first;
    if (last.items.isNotEmpty) return last.items.last.id;
  }
  return null;
}

final playAnimeProvider = FutureProvider.autoDispose.family<int?, int>((
  ref,
  id,
) async {
  final seasons = (await ref.watch(seasonsProvider(id).future)).value;
  final repo = await ref.watch(catalogRepositoryProvider.future);
  return firstPlayableEpisode(seasons, (seasonId, page) async {
    if (!ref.mounted) throw StateError('Playback route disposed');
    return (await repo.episodes(seasonId, page: page)).value;
  });
}, retry: (_, error) => null);
