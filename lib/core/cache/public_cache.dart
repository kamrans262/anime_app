import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../config/config_providers.dart';
import '../network/json_contract.dart';

abstract interface class PublicCache {
  Future<CacheEntry?> read(String key);
  Future<void> write(String key, CacheEntry entry);
  Future<void> remove(String key);
  Future<void> clear();
}

final class CacheEntry {
  const CacheEntry(this.value, this.savedAt);
  final Object? value;
  final DateTime savedAt;
  bool fresh(Duration ttl, DateTime now) =>
      !savedAt.isAfter(now) && now.difference(savedAt) < ttl;
}

final class MemoryPublicCache implements PublicCache {
  final _entries = <String, CacheEntry>{};
  @override
  Future<CacheEntry?> read(String key) async => _entries[key];
  @override
  Future<void> write(String key, CacheEntry entry) async {
    _entries[key] = entry;
  }

  @override
  Future<void> remove(String key) async {
    _entries.remove(key);
  }

  @override
  Future<void> clear() async {
    _entries.clear();
  }
}

final class HivePublicCache implements PublicCache {
  HivePublicCache(this._box, this._prefix);
  final Box<String> _box;
  final String _prefix;
  static const maxEntries = 150;
  static const maxEntryChars = 500000;

  @override
  Future<CacheEntry?> read(String key) async {
    final stored = _box.get('$_prefix$key');
    if (stored == null) return null;
    try {
      final data = object(jsonDecode(stored));
      final entry = CacheEntry(
        data['value'],
        DateTime.parse(string(data['saved_at'])),
      );
      if (DateTime.now().difference(entry.savedAt) > const Duration(days: 7)) {
        await remove(key);
        return null;
      }
      return entry;
    } on FormatException {
      await remove(key);
      return null;
    }
  }

  @override
  Future<void> write(String key, CacheEntry entry) async {
    final encoded = jsonEncode({
      'saved_at': entry.savedAt.toIso8601String(),
      'value': entry.value,
    });
    if (encoded.length > maxEntryChars) return;
    await _box.put('$_prefix$key', encoded);
    while (_box.length > maxEntries) {
      await _box.deleteAt(0);
    }
  }

  @override
  Future<void> remove(String key) => _box.delete('$_prefix$key');

  @override
  Future<void> clear() => _box.deleteAll(
    _box.keys
        .whereType<String>()
        .where((key) => key.startsWith(_prefix))
        .toList(),
  );
}

final publicCacheProvider = FutureProvider<PublicCache>((ref) async {
  final config = ref.watch(appConfigProvider);
  try {
    final dir = await getApplicationSupportDirectory();
    final box = await Hive.openBox<String>('donghua_public_v1', path: dir.path);
    ref.onDispose(() {
      box.close();
    });
    return HivePublicCache(box, '${config.apiBaseUrl}|');
  } catch (_) {
    // Storage failure must not prevent public browsing.
    return MemoryPublicCache();
  }
}, retry: (_, error) => null);
