import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';
import '../data/firebase_push_client.dart';
import '../data/notification_repository.dart';
import 'notification_providers.dart';

enum PushStatus {
  unavailable,
  disabled,
  waiting,
  permissionRequired,
  registered,
  serverDisabled,
  failed,
}

final pushOpenProvider = NotifierProvider<PushOpenSignal, int>(
  PushOpenSignal.new,
);

class PushOpenSignal extends Notifier<int> {
  @override
  int build() => 0;
  void openInbox() => state++;
}

final pushRegistrationProvider = FutureProvider.autoDispose
    .family<PushStatus, Object>((ref, scope) async {
      if (!FirebasePushClient.enabled || !FirebasePushClient.supported) {
        return PushStatus.unavailable;
      }
      if (ref.watch(memberScopeProvider) != scope) return PushStatus.disabled;
      final preferences = ref
          .watch(notificationPreferencesProvider)
          ?.asData
          ?.value;
      if (preferences == null) return PushStatus.waiting;
      final repository = ref.watch(notificationRepositoryProvider(scope));
      final actions = ref.watch(notificationActionsProvider);
      bool active() => ref.mounted && ref.read(memberScopeProvider) == scope;
      try {
        if (!preferences.push) {
          await repository.removeDevice();
          if (active()) await FirebasePushClient.disable();
          return PushStatus.disabled;
        }
        final client = await FirebasePushClient.messaging();
        if (!active()) return PushStatus.disabled;
        final permission = await client.getNotificationSettings();
        if (!FirebasePushClient.granted(permission)) {
          return PushStatus.permissionRequired;
        }
        if (defaultTargetPlatform == TargetPlatform.iOS &&
            await client.getAPNSToken() == null) {
          return PushStatus.waiting;
        }
        if (!active()) return PushStatus.disabled;
        await client.setAutoInitEnabled(true);
        final token = await client.getToken();
        if (!active()) return PushStatus.disabled;
        if (token == null || token.isEmpty) return PushStatus.waiting;
        final platform = defaultTargetPlatform == TargetPlatform.iOS
            ? 'ios'
            : 'android';
        final configured = await repository.registerDevice(token, platform);
        if (!active()) return PushStatus.disabled;

        final rotation = client.onTokenRefresh.listen((value) async {
          if (!active()) return;
          try {
            await repository.registerDevice(value, platform);
          } catch (_) {
            if (active()) ref.invalidateSelf();
          }
        });
        final foreground = FirebaseMessaging.onMessage.listen((_) {
          if (active()) actions?.refreshInbox();
        });
        final opened = FirebaseMessaging.onMessageOpenedApp.listen((_) {
          if (active()) {
            actions?.refreshInbox();
            ref.read(pushOpenProvider.notifier).openInbox();
          }
        });
        ref.onDispose(() {
          unawaited(rotation.cancel());
          unawaited(foreground.cancel());
          unawaited(opened.cancel());
        });
        // An authenticated inbox lookup is the only notification-tap destination.
        final initial = await client.getInitialMessage();
        if (initial != null && active()) {
          actions?.refreshInbox();
          ref.read(pushOpenProvider.notifier).openInbox();
        }
        return configured ? PushStatus.registered : PushStatus.serverDisabled;
      } catch (_) {
        return PushStatus.failed;
      }
    }, retry: (_, error) => null);
