import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/feedback/app_feedback.dart';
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

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(notificationPreferencesProvider);
    final actions = ref.watch(notificationActionsProvider);
    if (value == null) return const SizedBox.shrink();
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
            subtitle: const Text(
              'Saved to your account. Device push delivery requires Firebase setup.',
            ),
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
          if (_busy) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}
