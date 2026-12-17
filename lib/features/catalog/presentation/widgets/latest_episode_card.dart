import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/media/app_image.dart';
import '../../domain/catalog_models.dart';

class LatestEpisodeCard extends StatelessWidget {
  const LatestEpisodeCard({super.key, required this.episode});
  final Episode episode;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push(AppRoutes.episode(episode.id)),
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(url: episode.thumbnailUrl, aspectRatio: AppSizes.videoRatio),
              const Center(child: Icon(Icons.play_circle_fill, color: Colors.white, size: 34, shadows: [Shadow(blurRadius: 8, color: Colors.black)])),
              Positioned(
                bottom: 6,
                right: 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text('E${episode.number}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(episode.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall),
      ],
    ),
  );
}
