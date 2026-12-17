import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/animations/app_press_effect.dart';
import '../../../../shared/widgets/media/app_image.dart';

/// Reserve identical two-line title and one-line subtitle space in every grid
/// cell so different title lengths never change the poster alignment.
class AnimeCard extends StatelessWidget {
  const AnimeCard({
    super.key,
    required this.title,
    this.posterUrl,
    this.subtitle,
    this.onTap,
  });
  final String title;
  final String? posterUrl, subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      button: onTap != null,
      child: AppPressEffect(
        enabled: onTap != null,
        child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: AppImage(url: posterUrl)),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: scaler.scale(14) * 2.5 + 1,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontSize: 14, height: 1.25),
              ),
            ),
            SizedBox(
              height: scaler.scale(12) * 1.25 + 1,
              child: Text(
                subtitle ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.25,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
