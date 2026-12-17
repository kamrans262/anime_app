import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/media/app_image.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../catalog/application/catalog_providers.dart';

/// Real data preview for the Phase 4 route. Full season selection and playback follow in Phase 6.
class AnimeRouteScreen extends ConsumerWidget {
  const AnimeRouteScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppHeader(title: 'Anime'),
    body: AsyncContent(
      value: ref.watch(animeDetailsProvider(id)),
      onRetry: () => ref.invalidate(animeDetailsProvider(id)),
      builder: (result) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: SizedBox(
              width: 180,
              child: AppImage(url: result.value.posterUrl),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            result.value.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(result.value.status),
          if (result.value.description != null) Text(result.value.description!),
        ],
      ),
    ),
  );
}

class EpisodeRouteScreen extends ConsumerWidget {
  const EpisodeRouteScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context, WidgetRef ref) => AppScaffold(
    header: const AppHeader(title: 'Episode'),
    body: AsyncContent(
      value: ref.watch(episodeProvider(id)),
      onRetry: () => ref.invalidate(episodeProvider(id)),
      builder: (result) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppImage(
            url: result.value.thumbnailUrl,
            aspectRatio: AppSizes.videoRatio,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            result.value.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (result.value.description != null) Text(result.value.description!),
          TextButton(
            onPressed: () =>
                context.push(AppRoutes.anime(result.value.animeId)),
            child: const Text('View anime'),
          ),
          const Text('Video playback will be enabled in the streaming phase.'),
        ],
      ),
    ),
  );
}
