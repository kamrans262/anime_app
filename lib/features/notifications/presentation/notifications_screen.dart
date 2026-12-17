import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../application/notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inbox = ref.watch(inboxProvider);
    final actions = ref.watch(notificationActionsProvider);
    return AppScaffold(
      header: AppHeader(
        title: 'Notifications',
        actions: [
          if (actions != null)
            IconButton(
              tooltip: 'Mark all as read',
              icon: const Icon(Icons.done_all),
              onPressed: () async {
                try {
                  await actions.readAll();
                } catch (_) {
                  if (context.mounted) {
                    AppFeedback.showMessage(
                      context,
                      'Unable to update notifications',
                    );
                  }
                }
              },
            ),
        ],
      ),
      body: inbox == null
          ? const AppStateView(
              state: AppViewState.guest,
              title: 'Sign in to see notifications',
            )
          : AsyncContent(
              value: inbox,
              onRetry: () => ref.invalidate(inboxProvider),
              builder: (result) => Column(
                children: [
                  if (result.page.items.isEmpty)
                    const AppStateView(
                      state: AppViewState.empty,
                      title: 'No notifications',
                    ),
                  for (final item in result.page.items)
                    ListTile(
                      title: Text(item.title),
                      subtitle: item.body == null ? null : Text(item.body!),
                      leading: Icon(
                        item.readAt == null
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_none,
                      ),
                      onTap: () async {
                        try {
                          if (item.readAt == null) await actions?.read(item.id);
                          if (!context.mounted) return;
                          if (item.episodeId != null) {
                            context.push(AppRoutes.episode(item.episodeId!));
                          } else if (item.animeId != null) {
                            context.push(AppRoutes.anime(item.animeId!));
                          }
                        } catch (_) {
                          if (context.mounted) {
                            AppFeedback.showMessage(
                              context,
                              'Unable to update notification',
                            );
                          }
                        }
                      },
                    ),
                ],
              ),
            ),
    );
  }
}
