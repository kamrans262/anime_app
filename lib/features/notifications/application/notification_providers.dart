import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../data/notification_repository.dart';
import '../domain/notification_models.dart';

final inboxProvider = FutureProvider.autoDispose<NotificationInbox>(
  (ref) => ref.watch(notificationRepositoryProvider).inbox(),
  retry: (_, error) => null,
);
final unreadCountProvider = Provider<int>((ref) {
  if (ref.watch(currentMemberProvider) == null) return 0;
  return ref.watch(inboxProvider).asData?.value.unreadCount ?? 0;
});
final notificationPreferencesProvider = FutureProvider.autoDispose(
  (ref) => ref.watch(notificationRepositoryProvider).preferences(),
  retry: (_, error) => null,
);
