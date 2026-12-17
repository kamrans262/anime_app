import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../catalog/presentation/widgets/episode_card.dart';
import '../application/library_providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider);
    return TabContent(
      storageKey: 'library',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Library'),
          if (bookmarks == null)
            AppStateView(
              state: AppViewState.guest,
              title: 'Your library awaits',
              message: 'Sign in to access your saved anime.',
              actionLabel: 'Sign in',
              onAction: () =>
                  context.push(AppRoutes.loginFor(AppRoutes.library)),
            )
          else
            AsyncContent(
              value: bookmarks,
              onRetry: () => ref.read(bookmarkRefreshProvider)?.call(),
              builder: (page) => Column(
                children: [
                  if (page.items.isEmpty)
                    const AppStateView(
                      state: AppViewState.empty,
                      title: 'No bookmarks yet',
                    ),
                  for (final anime in page.items)
                    EpisodeCard(
                      title: anime.title,
                      subtitle: anime.status,
                      imageUrl: anime.posterUrl,
                      onTap: () => context.push(AppRoutes.anime(anime.id)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
