import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../buttons/app_button.dart';

enum AppViewState { loading, empty, error, offline, guest }

class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.state,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });
  final AppViewState state;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state == AppViewState.loading)
            const CircularProgressIndicator()
          else
            Icon(
              switch (state) {
                AppViewState.empty => Icons.inbox_outlined,
                AppViewState.error => Icons.error_outline_rounded,
                AppViewState.offline => Icons.wifi_off_rounded,
                AppViewState.guest => Icons.lock_outline_rounded,
                AppViewState.loading => Icons.hourglass_empty,
              },
              size: 36,
              color: Theme.of(context).colorScheme.primary,
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(message!, textAlign: TextAlign.center),
          ],
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    ),
  );
}
