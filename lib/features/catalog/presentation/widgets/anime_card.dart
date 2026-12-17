import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/media/app_image.dart';

/// Presentation-only card; business state is owned by catalog/library providers.
class AnimeCard extends StatelessWidget {
  const AnimeCard({super.key, required this.title, this.posterUrl, this.onTap});
  final String title;
  final String? posterUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Center(
            child: AppImage(url: posterUrl, semanticLabel: title),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    ),
  );
}
