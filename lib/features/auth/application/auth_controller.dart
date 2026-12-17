import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../notifications/data/firebase_push_client.dart';
import '../data/auth_repository.dart';
import '../data/session_storage.dart';
import '../domain/member.dart';

final authProvider = AsyncNotifierProvider<AuthController, MemberSession?>(
  AuthController.new,
  retry: (_, error) => null,
);
final currentMemberProvider = Provider<Member?>(
  (ref) => ref.watch(authProvider).asData?.value?.member,
);

/// A fresh opaque identity for each login, never a token or user ID.
final memberScopeProvider = Provider<Object?>((ref) {
  final session = ref.watch(authProvider).asData?.value;
  return session == null || session.expired ? null : session.scope;
});

class AuthController extends AsyncNotifier<MemberSession?> {
  bool _busy = false;
  @override
  Future<MemberSession?> build() async {
    final storage = ref.watch(sessionStorageProvider);
    final repo = ref.watch(authRepositoryProvider);
    final credential = await storage.read();
    if (credential == null) return null;
    try {
      final member = await repo.me(credential.token);
      return MemberSession(
        token: credential.token,
        expiresAt: credential.expiresAt,
        member: member,
      );
    } on ApiFailure catch (e) {
      if (e.kind != FailureKind.unauthorized) rethrow;
      await storage.clear();
      return null;
    }
  }

  Future<void> _authenticate(Future<MemberSession> Function() call) async {
    if (_busy || state.isLoading || state.asData?.value != null) return;
    _busy = true;
    state = const AsyncLoading();
    try {
      final session = await call();
      if (session.expired) {
        throw const ApiFailure(FailureKind.unauthorized, 'Session expired.');
      }
      await ref.read(sessionStorageProvider).save(session);
      if (ref.mounted) state = AsyncData(session);
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
    } finally {
      _busy = false;
    }
  }

  Future<void> login({
    required String email,
    required String password,
    String deviceName = 'Donghua4All mobile',
  }) => _authenticate(
    () => ref
        .read(authRepositoryProvider)
        .login(email: email, password: password, deviceName: deviceName),
  );

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
    String deviceName = 'Donghua4All mobile',
  }) => _authenticate(
    () => ref
        .read(authRepositoryProvider)
        .register(
          name: name,
          email: email,
          password: password,
          confirmation: confirmation,
          deviceName: deviceName,
        ),
  );

  Future<void> expireIfCurrent(String token) async {
    if (state.asData?.value?.token != token || _busy) return;
    _busy = true;
    state = const AsyncLoading();
    try {
      await ref.read(sessionStorageProvider).clear();
      await FirebasePushClient.disable();
      if (ref.mounted) state = const AsyncData(null);
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
    } finally {
      _busy = false;
    }
  }

  Future<void> logout() async {
    if (_busy || state.isLoading) return;
    final session = state.asData?.value;
    _busy = true;
    state = const AsyncLoading();
    try {
      await ref.read(sessionStorageProvider).clear();
      await FirebasePushClient.disable();
      if (session != null) {
        try {
          await ref.read(authRepositoryProvider).logout(session.token);
        } on ApiFailure {
          // Local sign-out remains possible offline. Remote token may expire naturally.
        }
      }
      if (ref.mounted) state = const AsyncData(null);
    } catch (error, stack) {
      if (ref.mounted) state = AsyncError(error, stack);
    } finally {
      _busy = false;
    }
  }

  Future<void> refreshMember() async {
    final session = state.asData?.value;
    if (session == null) return;
    try {
      final member = await ref.read(authRepositoryProvider).me(session.token);
      if (ref.mounted && state.asData?.value?.token == session.token) {
        state = AsyncData(session.withMember(member));
      }
    } on ApiFailure catch (error) {
      if (error.kind == FailureKind.unauthorized && ref.mounted) {
        await expireIfCurrent(session.token);
      }
      rethrow;
    }
  }

  Future<void> resendVerification() async {
    final session = state.asData?.value;
    if (session == null) return;
    try {
      await ref.read(authRepositoryProvider).resendVerification(session.token);
    } on ApiFailure catch (error) {
      if (error.kind == FailureKind.unauthorized && ref.mounted) {
        await expireIfCurrent(session.token);
      }
      rethrow;
    }
  }

  Future<void> updateName(String name) async {
    final session = state.asData?.value;
    if (session == null || _busy) return;
    final member = await ref
        .read(authRepositoryProvider)
        .updateName(session.token, name);
    if (ref.mounted && state.asData?.value?.token == session.token) {
      state = AsyncData(session.withMember(member));
    }
  }

  Future<void> changePassword(
    String current,
    String password,
    String confirmation,
  ) async {
    final session = state.asData?.value;
    if (session == null) return;
    await ref
        .read(authRepositoryProvider)
        .changePassword(session.token, current, password, confirmation);
    if (ref.mounted) await expireIfCurrent(session.token);
  }
}
