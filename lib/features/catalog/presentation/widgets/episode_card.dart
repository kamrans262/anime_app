import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/animations/app_press_effect.dart';
import '../../../../shared/widgets/indicators/app_progress_bar.dart';
import '../../../../shared/widgets/media/app_image.dart';

class EpisodeCard extends StatelessWidget {
  const EpisodeCard({
    super.key,
    required this.title,
    this.subtitle,
    this.imageUrl,
    this.progress,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? imageUrl;
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppPressEffect(
    enabled: onTap != null,
    child: InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(
            flex: 2,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: AppImage(url: imageUrl, aspectRatio: AppSizes.videoRatio),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                if (subtitle != null) Text(subtitle!),
                if (progress != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppProgressBar(progress: progress!, label: 'Watch progress'),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    ),
  );
}
