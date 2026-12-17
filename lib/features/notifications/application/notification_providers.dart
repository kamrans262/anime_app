import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../data/notification_repository.dart';
import '../domain/notification_models.dart';

final _inbox = FutureProvider.autoDispose.family<NotificationInbox, Object>(
  (ref, scope) => ref.watch(notificationRepositoryProvider(scope)).inbox(),
  retry: (_, error) => null,
);
final _preferences = FutureProvider.autoDispose
    .family<NotificationPreferences, Object>(
      (ref, scope) =>
          ref.watch(notificationRepositoryProvider(scope)).preferences(),
      retry: (_, error) => null,
    );

final inboxProvider = Provider.autoDispose<AsyncValue<NotificationInbox>?>((
  ref,
) {
  final scope = ref.watch(memberScopeProvider);
  return scope == null ? null : ref.watch(_inbox(scope));
});
final unreadCountProvider = Provider.autoDispose<int>(
  (ref) => ref.watch(inboxProvider)?.asData?.value.unreadCount ?? 0,
);
final notificationPreferencesProvider =
    Provider.autoDispose<AsyncValue<NotificationPreferences>?>((ref) {
      final scope = ref.watch(memberScopeProvider);
      return scope == null ? null : ref.watch(_preferences(scope));
    });

final notificationActionsProvider = Provider.autoDispose<NotificationActions?>((
  ref,
) {
  final scope = ref.watch(memberScopeProvider);
  if (scope == null) return null;
  return NotificationActions(
    ref.watch(notificationRepositoryProvider(scope)),
    () {
      if (ref.mounted) ref.invalidate(_inbox(scope));
    },
    () {
      if (ref.mounted) ref.invalidate(_preferences(scope));
    },
  );
});

final class NotificationActions {
  const NotificationActions(
    this.repository,
    this._refreshInbox,
    this._refreshPreferences,
  );
  final NotificationRepository repository;
  final void Function() _refreshInbox, _refreshPreferences;
  void refreshInbox() => _refreshInbox();

  Future<void> read(int id) async {
    await repository.read(id);
    _refreshInbox();
  }

  Future<void> readAll() async {
    await repository.readAll();
    _refreshInbox();
  }

  Future<void> updatePreferences(NotificationPreferences value) async {
    await repository.updatePreferences(value);
    _refreshPreferences();
  }
}
