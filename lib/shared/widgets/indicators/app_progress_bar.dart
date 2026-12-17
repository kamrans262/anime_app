import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.progress,
    this.label = 'Progress',
  });

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.pill),
    child: LinearProgressIndicator(
      value: progress.isFinite ? progress.clamp(0.0, 1.0).toDouble() : 0,
      minHeight: AppSpacing.xs,
      color: AppColors.highlight,
      backgroundColor: AppColors.elevatedSurface,
      semanticsLabel: label,
    ),
  );
}
