import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    constraints: const BoxConstraints(
      minWidth: AppSizes.touch,
      minHeight: AppSizes.touch,
    ),
    tooltip: tooltip,
    onPressed: onPressed,
    icon: icon,
  );
}
