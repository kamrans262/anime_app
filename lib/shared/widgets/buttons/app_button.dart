import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../animations/app_press_effect.dart';

enum AppButtonVariant { primary, secondary, outlined, text, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          ?icon,
        if (isLoading || icon != null) const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: action,
        child: content,
      ),
      AppButtonVariant.secondary => FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.elevatedSurface,
          foregroundColor: AppColors.text,
        ),
        child: content,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: action,
        child: content,
      ),
      AppButtonVariant.text => TextButton(onPressed: action, child: content),
      AppButtonVariant.destructive => FilledButton(
        onPressed: action,
        style: FilledButton.styleFrom(backgroundColor: AppColors.destructive),
        child: content,
      ),
    };
    return Semantics(
      liveRegion: isLoading,
      child: AppPressEffect(
        enabled: action != null,
        child: fullWidth
            ? SizedBox(width: double.infinity, child: button)
            : button,
      ),
    );
  }
}
