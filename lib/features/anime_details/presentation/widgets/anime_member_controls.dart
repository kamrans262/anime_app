import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/app_feedback.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../library/application/library_providers.dart';

class AnimeMemberControls extends ConsumerWidget {
  const AnimeMemberControls({super.key, required this.animeId});
  final int animeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(memberScopeProvider) == null) {
      return AppButton(
        label: 'Sign in to save or follow',
        variant: AppButtonVariant.outlined,
        onPressed: () =>
            context.push(AppRoutes.loginFor(AppRoutes.anime(animeId))),
      );
    }
    final value = ref.watch(animeMemberStateProvider(animeId));
    final actions = ref.watch(animeMemberActionsProvider(animeId));
    final current = value?.asData?.value;
    if (current == null || actions == null) {
      return Text(
        value?.hasError == true
            ? 'Unable to load your anime preferences'
            : 'Loading your preferences…',
      );
    }
    Future<void> run(Future<void> Function() action) async {
      try {
        await action();
      } catch (_) {
        if (context.mounted) {
          AppFeedback.showMessage(context, 'Unable to update. Please retry.');
        }
      }
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppButton(
          label: current.bookmarked ? 'Saved' : 'Save',
          icon: Icon(
            current.bookmarked ? Icons.bookmark : Icons.bookmark_border,
          ),
          variant: AppButtonVariant.secondary,
          onPressed: () => run(() => actions.bookmark(!current.bookmarked)),
        ),
        AppButton(
          label: current.following ? 'Following' : 'Follow',
          icon: Icon(
            current.following
                ? Icons.notifications_active
                : Icons.notifications_none,
          ),
          variant: AppButtonVariant.secondary,
          onPressed: () => run(() => actions.follow(!current.following)),
        ),
        AppButton(
          label: current.rating == null ? 'Rate' : 'Rated ${current.rating}/5',
          icon: const Icon(Icons.star_outline),
          variant: AppButtonVariant.outlined,
          onPressed: () async {
            final score = await AppFeedback.sheet<int>(
              context,
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Your rating',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Wrap(
                      children: [
                        for (var i = 1; i <= 5; i++)
                          AppButton(
                            label: '$i ★',
                            variant: AppButtonVariant.text,
                            onPressed: () => Navigator.pop(context, i),
                          ),
                      ],
                    ),
                    if (current.rating != null)
                      AppButton(
                        label: 'Remove rating',
                        variant: AppButtonVariant.text,
                        onPressed: () => Navigator.pop(context, 0),
                      ),
                  ],
                ),
              ),
            );
            if (score != null && context.mounted) {
              // A sheet can outlive an account; do not apply an old user's selection.
              if (ref.read(animeMemberActionsProvider(animeId)) == actions) {
                await run(() => actions.rate(score == 0 ? null : score));
              }
            }
          },
        ),
      ],
    );
  }
}
