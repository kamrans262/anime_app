import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../buttons/app_button.dart';

abstract final class AppFeedback {
  static void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    bool destructive = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        animationStyle: AnimationStyle(duration: AppMotion.of(context, AppMotion.page), reverseDuration: AppMotion.of(context, AppMotion.standard), curve: AppMotion.curve),
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            AppButton(
              label: 'Cancel',
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.pop(context, false),
            ),
            AppButton(
              label: confirmLabel,
              variant: destructive
                  ? AppButtonVariant.destructive
                  : AppButtonVariant.primary,
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ) ??
      false;

  static Future<T?> sheet<T>(BuildContext context, Widget child) =>
      showModalBottomSheet<T>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        sheetAnimationStyle: AnimationStyle(duration: AppMotion.of(context, AppMotion.page), reverseDuration: AppMotion.of(context, AppMotion.standard)),
        constraints: const BoxConstraints(maxWidth: AppSizes.formMax),
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: child,
        ),
      );
}
