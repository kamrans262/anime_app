import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/feedback/app_feedback.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../auth/application/auth_controller.dart';
import '../../application/push_registration.dart';
import '../../data/firebase_push_client.dart';
import '../../../../shared/widgets/states/async_content.dart';
import '../../application/notification_providers.dart';
import '../../domain/notification_models.dart';

class NotificationSettings extends ConsumerStatefulWidget {
  const NotificationSettings({super.key});
  @override
  ConsumerState<NotificationSettings> createState() =>
      _NotificationSettingsState();
}

class _NotificationSettingsState extends ConsumerState<NotificationSettings> {
  bool _busy = false;

  Future<void> _save(NotificationPreferences value) async {
    if (_busy) return;
    final actions = ref.read(notificationActionsProvider);
    if (actions == null) return;
    setState(() => _busy = true);
    try {
      await actions.updatePreferences(value);
    } catch (_) {
      if (mounted) {
        AppFeedback.showMessage(
          context,
          'Unable to save notification preferences',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enableDevice(Object scope) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final allowed = await FirebasePushClient.requestPermission();
      if (mounted && ref.read(memberScopeProvider) == scope) {
        ref.invalidate(pushRegistrationProvider(scope));
        if (!allowed) {
          AppFeedback.showMessage(
            context,
            'Allow notifications in your device settings.',
          );
        }
      }
    } catch (_) {
      if (mounted) {
        AppFeedback.showMessage(
          context,
          'Firebase setup is unavailable. Check your client configuration.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _status(PushStatus? status) => switch (status) {
    PushStatus.registered =>
      'This device is registered for push notifications.',
    PushStatus.serverDisabled =>
      'Device registered. Server push delivery is not enabled.',
    PushStatus.permissionRequired =>
      'Device notification permission is required.',
    PushStatus.failed => 'Unable to register this device. Retry setup.',
    PushStatus.waiting =>
      'Waiting for device registration or Apple APNs token.',
    PushStatus.disabled => 'Push delivery is disabled for this account.',
    PushStatus.unavailable => 'Firebase client configuration is not enabled.',
    null => 'Checking device registration…',
  };

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(notificationPreferencesProvider);
    final actions = ref.watch(notificationActionsProvider);
    if (value == null) return const SizedBox.shrink();
    final scope = ref.watch(memberScopeProvider);
    final push = scope == null
        ? null
        : ref.watch(pushRegistrationProvider(scope)).asData?.value;
    return AsyncContent(
      value: value,
      onRetry: () => actions?.refreshPreferences(),
      builder: (settings) => Column(
        children: [
          SwitchListTile(
            title: const Text('Episode releases'),
            value: settings.episodes,
            onChanged: _busy
                ? null
                : (value) => _save(
                    NotificationPreferences(
                      episodes: value,
                      announcements: settings.announcements,
                      push: settings.push,
                    ),
                  ),
          ),
          SwitchListTile(
            title: const Text('Announcements'),
            value: settings.announcements,
            onChanged: _busy
                ? null
                : (value) => _save(
                    NotificationPreferences(
                      episodes: settings.episodes,
                      announcements: value,
                      push: settings.push,
                    ),
                  ),
          ),
          SwitchListTile(
            title: const Text('Push preference'),
            subtitle: const Text('Control push delivery for your account.'),
            value: settings.push,
            onChanged: _busy
                ? null
                : (value) => _save(
                    NotificationPreferences(
                      episodes: settings.episodes,
                      announcements: settings.announcements,
                      push: value,
                    ),
                  ),
          ),
          ListTile(
            title: const Text('Device push status'),
            subtitle: Text(_status(push)),
          ),
          if (settings.push &&
              scope != null &&
              FirebasePushClient.enabled &&
              push != PushStatus.registered)
            AppButton(
              label: 'Enable / retry device notifications',
              onPressed: _busy ? null : () => _enableDevice(scope),
            ),
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
