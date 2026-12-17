import 'package:anime_app/core/network/json_contract.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/player/application/episode_navigation.dart';
import 'package:flutter_test/flutter_test.dart';

Episode episode(int number) => Episode(
  id: number,
  seasonId: 1,
  animeId: 1,
  seasonNumber: 1,
  number: number,
  title: 'Episode $number',
);
void main() {
  test('finds neighbors across a descending pagination boundary', () async {
    final requested = <int>[];
    final all = List.generate(100, (i) => episode(100 - i));
    Future<Page<Episode>> fetch(int page) async {
      requested.add(page);
      return Page(
        items: all.skip((page - 1) * 20).take(20).toList(),
        current: page,
        last: 5,
        total: 100,
      );
    }

    final result = await locateNeighbors(episode(60), fetch);
    expect(result.previous?.number, 59);
    expect(result.next?.number, 61);
    expect(requested.toSet().length, requested.length);
    final first = await locateNeighbors(episode(100), fetch);
    expect(first.next, isNull);
    expect(first.previous?.number, 99);
    final last = await locateNeighbors(episode(1), fetch);
    expect(last.previous, isNull);
    expect(last.next?.number, 2);
  });
}
