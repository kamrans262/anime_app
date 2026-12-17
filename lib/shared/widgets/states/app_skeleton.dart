import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

/// Static skeletons intentionally avoid perpetual GPU work.
class AppSkeleton extends StatelessWidget {
  const AppSkeleton({super.key, this.aspectRatio = AppSizes.posterRatio});
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.elevatedSurface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
    ),
  );
}
