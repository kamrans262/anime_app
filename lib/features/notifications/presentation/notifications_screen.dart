import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/layout/page_controls.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../auth/application/auth_controller.dart';
import '../application/notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _Inbox(key: ObjectKey(ref.watch(memberScopeProvider)));
}

class _Inbox extends ConsumerStatefulWidget {
  const _Inbox({super.key});
  @override
  ConsumerState<_Inbox> createState() => _InboxState();
}

class _InboxState extends ConsumerState<_Inbox> {
  int _page = 1;
  bool _busy = false;

  Future<void> _run(Future<void> Function() request) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await request();
    } catch (_) {
      if (mounted) {
        AppFeedback.showMessage(context, 'Unable to update notifications');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inbox = ref.watch(inboxPageProvider(_page));
    final actions = ref.watch(notificationActionsProvider);
    String? previousDay;
    return AppScaffold(
      header: AppHeader(
        title: 'Notifications',
        actions: [
          if (actions != null) ...[
            IconButton(
              tooltip: 'Refresh notifications',
              icon: const Icon(Icons.refresh),
              onPressed: _busy ? null : actions.refreshInbox,
            ),
            IconButton(
              tooltip: 'Mark all as read',
              icon: const Icon(Icons.done_all),
              onPressed: _busy ? null : () => _run(actions.readAll),
            ),
          ],
        ],
      ),
      body: inbox == null
          ? const AppStateView(
              state: AppViewState.guest,
              title: 'Sign in to see notifications',
            )
          : AsyncContent(
              value: inbox,
              onRetry: () => actions?.refreshInbox(),
              builder: (result) {
                final children = <Widget>[];
                for (final item in result.page.items) {
                  final local = item.createdAt.toLocal();
                  final day = MaterialLocalizations.of(context)
                      .formatFullDate(local);
                  if (previousDay != day) {
                    children.add(SectionHeader(title: day));
                    previousDay = day;
                  }
                  children.add(
                    ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        [
                          if (item.body != null) item.body!,
                          MaterialLocalizations.of(context)
                              .formatTimeOfDay(TimeOfDay.fromDateTime(local)),
                        ].join('\n'),
                      ),
                      leading: Icon(
                        item.readAt == null
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_none,
                      ),
                      trailing: item.readAt == null
                          ? const Icon(Icons.circle, size: 10)
                          : null,
                      onTap: _busy
                          ? null
                          : () => _run(() async {
                              final scope = ref.read(memberScopeProvider);
                              if (item.readAt == null) {
                                await actions?.read(item.id);
                              }
                              if (!mounted ||
                                  ref.read(memberScopeProvider) != scope) {
                                return;
                              }
                              if (item.episodeId != null) {
                                if (context.mounted) {
                                  context.push(
                                    AppRoutes.episode(item.episodeId!),
                                  );
                                }
                              } else if (item.animeId != null) {
                                if (context.mounted) {
                                  context.push(AppRoutes.anime(item.animeId!));
                                }
                              }
                            }),
                    ),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_busy) const LinearProgressIndicator(),
                    if (result.page.items.isEmpty)
                      const AppStateView(
                        state: AppViewState.empty,
                        title: 'No notifications',
                      ),
                    ...children,
                    PageControls(
                      current: _page,
                      last: result.page.last,
                      onChanged: (value) => setState(() => _page = value),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
