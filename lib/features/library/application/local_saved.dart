import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/config/config_providers.dart';
import '../../catalog/domain/catalog_models.dart';

abstract interface class SavedStore {
  Future<List<Anime>> read();
  Future<void> write(List<Anime> items);
}

class HiveSavedStore implements SavedStore {
  HiveSavedStore(this.box, this.key);
  final Box<String> box;
  final String key;

  @override
  Future<List<Anime>> read() async {
    final raw = box.get(key);
    if (raw == null) return [];
    final items = jsonDecode(raw) as List;
    return items
        .map((item) => Anime.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  @override
  Future<void> write(List<Anime> items) => box.put(
    key,
    jsonEncode([
      for (final item in items)
        {
          'id': item.id,
          'title': item.title,
          'slug': item.slug,
          'status': item.status,
          'poster_url': item.posterUrl,
        },
    ]),
  );
}

final savedStoreProvider = FutureProvider<SavedStore>((ref) async {
  final config = ref.watch(appConfigProvider);
  final directory = await getApplicationSupportDirectory();
  final box = await Hive.openBox<String>(
    'donghua_saved_v1',
    path: directory.path,
  );
  ref.onDispose(() {
    box.close();
  });
  return HiveSavedStore(box, config.apiBaseUrl.toString());
}, retry: (_, error) => null);

final localSavedProvider =
    AsyncNotifierProvider<LocalSavedController, List<Anime>>(
      LocalSavedController.new,
      retry: (_, error) => null,
    );

class LocalSavedController extends AsyncNotifier<List<Anime>> {
  bool _busy = false;

  @override
  Future<List<Anime>> build() async =>
      (await ref.watch(savedStoreProvider.future)).read();

  Future<void> toggle(Anime anime) async {
    final current = state.asData?.value;
    if (current == null || _busy) return;
    final next = current.any((item) => item.id == anime.id)
        ? current.where((item) => item.id != anime.id).toList()
        : [anime, ...current];
    _busy = true;
    try {
      final store = await ref.read(savedStoreProvider.future);
      await store.write(next);
      if (ref.mounted) state = AsyncData(next);
    } finally {
      _busy = false;
    }
  }
}
