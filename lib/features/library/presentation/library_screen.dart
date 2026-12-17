import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/feedback/app_feedback.dart';
import '../../../shared/widgets/inputs/app_filter_chip.dart';
import '../../../shared/widgets/layout/page_controls.dart';
import '../../../shared/widgets/layout/section_header.dart';
import '../../../shared/widgets/layout/tab_content.dart';
import '../../../shared/widgets/states/async_content.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../../auth/application/auth_controller.dart';
import '../../catalog/presentation/widgets/episode_card.dart';
import '../application/library_providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(memberScopeProvider);
    if (scope == null) {
      return TabContent(
        storageKey: 'guest-library',
        child: AppStateView(
          state: AppViewState.guest,
          title: 'Your library awaits',
          message: 'Sign in to access your saved anime, followed shows and watch history.',
          actionLabel: 'Sign in',
          onAction: () =>
              context.push(AppRoutes.loginFor(AppRoutes.accountLibrary)),
        ),
      );
    }
    return _MemberLibrary(key: ObjectKey(scope));
  }
}

class _MemberLibrary extends ConsumerStatefulWidget {
  const _MemberLibrary({super.key});
  @override
  ConsumerState<_MemberLibrary> createState() => _MemberLibraryState();
}

class _MemberLibraryState extends ConsumerState<_MemberLibrary> {
  LibrarySection _section = LibrarySection.bookmarks;
  int _page = 1;
  bool _busy = false;
  String _label(LibrarySection section) => switch (section) {
    LibrarySection.bookmarks => 'Saved anime',
    LibrarySection.following => 'Following',
    LibrarySection.history => 'Watch history',
  };

  Future<void> _remove(int id, String title) async {
    if (_busy) return;
    final scope = ref.read(memberScopeProvider);
    final section = _section;
    final confirmed = await AppFeedback.confirm(
      context,
      title: 'Remove item?',
      message: 'Remove $title from ${_label(section).toLowerCase()}?',
      confirmLabel: 'Remove',
      destructive: true,
    );
    if (!confirmed || !mounted || ref.read(memberScopeProvider) != scope) {
      return;
    }
    final action = ref.read(libraryRemoveProvider);
    if (action == null) return;
    setState(() => _busy = true);
    try {
      await action(section, id);
      if (mounted) AppFeedback.showMessage(context, 'Removed');
    } catch (_) {
      if (mounted) AppFeedback.showMessage(context, 'Unable to remove item');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _retry() => ref.read(libraryRefreshProvider)(_section);

  @override
  Widget build(BuildContext context) {
    ref.watch(libraryRemoveProvider);
    final history = _section == LibrarySection.history;
    final animePage = history
        ? null
        : ref.watch(libraryAnimePageProvider((_section, _page)));
    final historyPage = history
        ? ref.watch(libraryHistoryPageProvider(_page))
        : null;
    return TabContent(
      storageKey: 'member-library',
      onRefresh: () async {
        _retry();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Library'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final section in LibrarySection.values)
                AppFilterChip(
                  label: _label(section),
                  selected: _section == section,
                  onSelected: (_) => setState(() {
                    _section = section;
                    _page = 1;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (animePage != null)
            AsyncContent(
              value: animePage,
              onRetry: _retry,
              builder: (page) => Column(
                children: [
                  if (page.items.isEmpty)
                    AppStateView(
                      state: AppViewState.empty,
                      title: 'No ${_label(_section).toLowerCase()} yet',
                    ),
                  for (final anime in page.items)
                    Row(
                      children: [
                        Expanded(
                          child: EpisodeCard(
                            title: anime.title,
                            subtitle: anime.status,
                            imageUrl: anime.posterUrl,
                            onTap: () =>
                                context.push(AppRoutes.anime(anime.id)),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove ${anime.title}',
                          onPressed: _busy
                              ? null
                              : () => _remove(anime.id, anime.title),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      ],
                    ),
                  PageControls(
                    current: _page,
                    last: page.last,
                    onChanged: (value) => setState(() => _page = value),
                  ),
                ],
              ),
            ),
          if (historyPage != null)
            AsyncContent(
              value: historyPage,
              onRetry: _retry,
              builder: (page) => Column(
                children: [
                  if (page.items.isEmpty)
                    const AppStateView(
                      state: AppViewState.empty,
                      title: 'No watch history yet',
                    ),
                  for (final item in page.items)
                    Row(
                      children: [
                        Expanded(
                          child: EpisodeCard(
                            title: item.animeTitle,
                            subtitle:
                                'S${item.seasonNumber} · E${item.episodeNumber} · ${item.completed ? 'Watched' : '${item.position ~/ 60}m ${item.position % 60}s'}',
                            imageUrl: item.thumbnailUrl,
                            progress: item.progress,
                            onTap: () =>
                                context.push(AppRoutes.episode(item.episodeId)),
                          ),
                        ),
                        IconButton(
                          tooltip:
                              'Remove episode ${item.episodeNumber} from history',
                          onPressed: _busy
                              ? null
                              : () => _remove(item.episodeId, item.animeTitle),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      ],
                    ),
                  PageControls(
                    current: _page,
                    last: page.last,
                    onChanged: (value) => setState(() => _page = value),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
