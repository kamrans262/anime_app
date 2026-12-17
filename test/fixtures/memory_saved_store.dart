import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/library/application/local_saved.dart';

class MemorySavedStore implements SavedStore {
  List<Anime> _items = [];
  @override
  Future<List<Anime>> read() async => List.of(_items);
  @override
  Future<void> write(List<Anime> items) async {
    _items = List.of(items);
  }
}
