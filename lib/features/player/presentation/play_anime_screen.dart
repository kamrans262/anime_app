import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/layout/app_scaffold.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../library/presentation/widgets/local_save_button.dart';
import '../application/play_anime.dart';
import 'episode_screen.dart';

class PlayAnimeScreen extends ConsumerWidget {
  const PlayAnimeScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(playAnimeProvider(id));
    final episodeId = playback.asData?.value;
    if (episodeId != null) return EpisodeRouteScreen(id: episodeId);
    final anime = ref.watch(animeDetailsProvider(id)).asData?.value.value;
    return AppScaffold(
      header: AppBar(
        title: Text(anime?.title ?? 'Now playing'),
        actions: [if (anime != null) LocalSaveButton(anime: anime)],
      ),
      body: AsyncContent(
        value: playback,
        onRetry: () {
          ref.invalidate(seasonsProvider(id));
          ref.invalidate(playAnimeProvider(id));
        },
        builder: (_) => const AppStateView(
          state: AppViewState.empty,
          title: 'No published episodes yet',
          message: 'Save this anime to watch when episodes are available.',
        ),
      ),
    );
  }
}
