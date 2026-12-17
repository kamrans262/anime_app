import 'package:anime_app/core/network/json_contract.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/library/application/local_saved.dart';
import 'package:anime_app/features/player/application/play_anime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fixtures/memory_saved_store.dart';

void main() {
  test(
    'direct play starts at earliest published episode on last descending page',
    () async {
      const seasons = [
        Season(
          id: 2,
          animeId: 1,
          animeTitle: 'Fixture',
          number: 2,
          title: 'S2',
          status: 'ongoing',
          latestEpisodeId: 80,
        ),
        Season(
          id: 1,
          animeId: 1,
          animeTitle: 'Fixture',
          number: 1,
          title: 'S1',
          status: 'completed',
          latestEpisodeId: 25,
        ),
      ];
      Episode episode(int n) => Episode(
        id: n,
        seasonId: 1,
        animeId: 1,
        seasonNumber: 1,
        number: n,
        title: 'Episode $n',
      );
      final calls = <(int, int)>[];
      final id = await firstPlayableEpisode(seasons, (season, page) async {
        calls.add((season, page));
        return Page(
          items: page == 1
              ? [episode(25), episode(6)]
              : [episode(5), episode(1)],
          current: page,
          last: 2,
          total: 25,
        );
      });
      expect(id, 1);
      expect(calls, [(1, 1), (1, 2)]);
    },
  );
  test(
    'local saves persist across provider containers without member session',
    () async {
      final store = MemorySavedStore();
      const anime = Anime(
        id: 1,
        title: 'Fixture',
        slug: 'fixture',
        status: 'ongoing',
      );
      var container = ProviderContainer(
        overrides: [savedStoreProvider.overrideWith((ref) async => store)],
      );
      await container.read(localSavedProvider.future);
      await container.read(localSavedProvider.notifier).toggle(anime);
      expect(container.read(localSavedProvider).requireValue.single.id, 1);
      container.dispose();
      container = ProviderContainer(
        overrides: [savedStoreProvider.overrideWith((ref) async => store)],
      );
      expect((await container.read(localSavedProvider.future)).single.id, 1);
      await container.read(localSavedProvider.notifier).toggle(anime);
      expect(container.read(localSavedProvider).requireValue, isEmpty);
      container.dispose();
    },
  );
}
