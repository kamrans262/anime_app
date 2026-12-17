import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/cache/public_cache.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../auth/application/auth_controller.dart';
import '../../notifications/presentation/widgets/notification_settings.dart';
import 'widgets/account_settings.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider);
    final member = ref.watch(currentMemberProvider);
    final scope = ref.watch(memberScopeProvider);
    return TabContent(
      storageKey: 'profile',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Profile'),
          if (member == null || scope == null) ...[
            Text(
              session.isLoading ? 'Checking session…' : 'Browse as a guest or sign in to personalize your experience.',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Sign in',
              fullWidth: true,
              onPressed: session.isLoading
                  ? null
                  : () => context.push(AppRoutes.loginFor(AppRoutes.profile)),
            ),
            if (session.hasError)
              AppButton(
                label: 'Retry saved session',
                variant: AppButtonVariant.text,
                onPressed: () => ref.invalidate(authProvider),
              ),
          ] else ...[
            AccountSettings(key: ObjectKey(scope), member: member),
            ListTile(
              leading: const Icon(Icons.library_books_outlined),
              title: const Text('Account library'),
              onTap: () => context.push(AppRoutes.accountLibrary),
            ),
            const SectionHeader(title: 'Notifications'),
            NotificationSettings(key: ObjectKey(scope)),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Sign out',
              variant: AppButtonVariant.outlined,
              onPressed: () async {
                final confirmed = await AppFeedback.confirm(
                  context,
                  title: 'Sign out?',
                  message: 'Your saved library remains in your account.',
                  confirmLabel: 'Sign out',
                );
                if (confirmed &&
                    context.mounted &&
                    ref.read(memberScopeProvider) == scope) {
                  await ref.read(authProvider.notifier).logout();
                }
              },
            ),
          ],
          const SectionHeader(title: 'Storage and privacy'),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('Clear cached catalog'),
            subtitle: const Text(
              'Removes saved public catalog data and decoded images, not your account or library.',
            ),
            onTap: () async {
              final confirmed = await AppFeedback.confirm(
                context,
                title: 'Clear cache?',
                message: 'Catalog data will be downloaded again when needed.',
              );
              if (!confirmed || !context.mounted) return;
              try {
                await (await ref.read(publicCacheProvider.future)).clear();
                PaintingBinding.instance.imageCache.clear();
                PaintingBinding.instance.imageCache.clearLiveImages();
                if (context.mounted) {
                  AppFeedback.showMessage(context, 'Cache cleared');
                }
              } catch (_) {
                if (context.mounted) {
                  AppFeedback.showMessage(context, 'Unable to clear cache');
                }
              }
            },
          ),
          const ListTile(
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('Privacy'),
            subtitle: Text(
              'Sign-in credentials use platform secure storage. Public catalog data is cached separately. Video providers handle their own embedded playback.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Donghua4All'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Donghua4All',
            ),
          ),
          if (kDebugMode)
            AppButton(
              label: 'Developer tools',
              variant: AppButtonVariant.text,
              onPressed: () => context.push(AppRoutes.diagnostics),
            ),
        ],
      ),
    );
  }
}
