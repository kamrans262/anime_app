import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../auth/application/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider);
    final member = ref.watch(currentMemberProvider);
    return TabContent(
      storageKey: 'profile',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Profile'),
          if (member == null) ...[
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
          ] else ...[
            Text(member.name, style: Theme.of(context).textTheme.headlineSmall),
            Text(member.email),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Sign out',
              variant: AppButtonVariant.outlined,
              onPressed: () => ref.read(authProvider.notifier).logout(),
            ),
          ],
          if (kDebugMode) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Developer tools',
              variant: AppButtonVariant.text,
              onPressed: () => context.push(AppRoutes.diagnostics),
            ),
          ],
        ],
      ),
    );
  }
}
