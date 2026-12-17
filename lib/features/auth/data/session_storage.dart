import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/config/config_providers.dart';
import '../../../core/network/json_contract.dart';
import '../domain/member.dart';

abstract interface class SessionStorage {
  Future<SavedCredential?> read();
  Future<void> save(MemberSession session);
  Future<void> clear();
}

final class SecureSessionStorage implements SessionStorage {
  SecureSessionStorage(this._storage, this._key);
  final FlutterSecureStorage _storage;
  final String _key;

  @override
  Future<SavedCredential?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      final j = object(jsonDecode(raw));
      final token = string(j['token']);
      final expires = DateTime.parse(string(j['expires_at']));
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(token) ||
          !expires.isAfter(DateTime.now())) {
        await clear();
        return null;
      }
      return SavedCredential(token, expires);
    } on FormatException {
      await clear();
      return null;
    }
  }

  @override
  Future<void> save(MemberSession session) => _storage.write(
    key: _key,
    value: jsonEncode({
      'token': session.token,
      'expires_at': session.expiresAt.toIso8601String(),
    }),
  );
  @override
  Future<void> clear() => _storage.delete(key: _key);
}

final sessionStorageProvider = Provider<SessionStorage>((ref) {
  final config = ref.watch(appConfigProvider);
  return SecureSessionStorage(
    const FlutterSecureStorage(),
    'donghua.session.v1.${config.apiBaseUrl}',
  );
});
