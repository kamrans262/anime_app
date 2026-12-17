import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../shared/animations/motion_entrance.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/layout/two_column_grid.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../catalog/presentation/widgets/playable_anime_card.dart';
import '../application/local_saved.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => TabContent(
    storageKey: 'saved',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Saved anime', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text('Stored on this device. No account needed.'),
        const SizedBox(height: 16),
        AsyncContent(
          value: ref.watch(localSavedProvider),
          onRetry: () {
            ref.invalidate(savedStoreProvider);
            ref.invalidate(localSavedProvider);
          },
          builder: (items) => AnimatedSize(
            duration: AppMotion.of(context, AppMotion.standard),
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: items.isEmpty
              ? const AppStateView(
                  state: AppViewState.empty,
                  title: 'No saved anime yet',
                  message: 'Tap the bookmark on an anime to save it.',
                )
              : TwoColumnGrid(
                  itemCount: items.length,
                  itemBuilder: (_, index) =>
                      MotionEntrance(key: ValueKey(items[index].id), order: index, child: PlayableAnimeCard(anime: items[index])),
                ),,
          ),
        ),
      ],
    ),
  );
}
