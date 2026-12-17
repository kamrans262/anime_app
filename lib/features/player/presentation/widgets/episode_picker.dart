import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/network/json_contract.dart' as api;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/animations/app_press_effect.dart';
import '../../../../shared/animations/motion_entrance.dart';
import '../../../catalog/application/catalog_providers.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../application/watch_catalog.dart';

class EpisodePicker extends ConsumerStatefulWidget {
  const EpisodePicker({super.key, required this.episode});
  final Episode episode;
  @override
  ConsumerState<EpisodePicker> createState() => _EpisodePickerState();
}

class _EpisodePickerState extends ConsumerState<EpisodePicker> {
  int? _seasonId;

  @override
  Widget build(BuildContext context) {
    final episode = widget.episode;
    final seasons = ref.watch(seasonsProvider(episode.animeId));
    final available = seasons.asData?.value.value ?? const <Season>[];
    final selected = _seasonId ?? episode.seasonId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (available.isEmpty)
                _NumberTile(
                  label: 'S${episode.seasonNumber}',
                  selected: true,
                  onTap: () {},
                ),
              for (final season in available)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: _NumberTile(
                    label: 'S${season.number}',
                    selected: selected == season.id,
                    onTap: () => setState(() => _seasonId = season.id),
                  ),
                ),
              if (seasons.hasError)
                IconButton(
                  tooltip: 'Retry seasons',
                  onPressed: () =>
                      ref.invalidate(seasonsProvider(episode.animeId)),
                  icon: const Icon(Icons.refresh),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        MotionEntrance(
          key: ValueKey(selected),
          child: _EpisodeRail(seasonId: selected, active: selected == episode.seasonId ? episode : null),
        ),
      ],
    );
  }
}

class _EpisodeRail extends ConsumerWidget {
  const _EpisodeRail({super.key, required this.seasonId, required this.active});
  final int seasonId;
  final Episode? active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = ref.watch(episodePageProvider((seasonId, 1)));
    final activeEpisode = active;
    final location = activeEpisode == null
        ? const AsyncData<int?>(0)
        : ref.watch(episodeRailIndexProvider(activeEpisode.id));
    if (first.hasError) {
      return TextButton.icon(
        onPressed: () => ref.invalidate(episodePageProvider((seasonId, 1))),
        icon: const Icon(Icons.refresh),
        label: const Text('Retry episodes'),
      );
    }
    final page = first.asData?.value.value;
    if (page == null || location.isLoading) {
      return const SizedBox(
        height: 48,
        child: Center(child: LinearProgressIndicator()),
      );
    }
    if (page.total == 0) return const Text('No published episodes');
    return _NumberRail(
      key: ValueKey((seasonId, page.total)),
      seasonId: seasonId,
      first: page,
      activeId: activeEpisode?.id,
      initialIndex: location.asData?.value ?? 0,
    );
  }
}

class _NumberRail extends StatefulWidget {
  const _NumberRail({
    super.key,
    required this.seasonId,
    required this.first,
    required this.activeId,
    required this.initialIndex,
  });
  final int seasonId;
  final api.Page<Episode> first;
  final int? activeId;
  final int initialIndex;

  @override
  State<_NumberRail> createState() => _NumberRailState();
}

class _NumberRailState extends State<_NumberRail> {
  ScrollController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final extent = _extent(context);
    _controller ??= ScrollController(
      initialScrollOffset: (widget.initialIndex * extent - extent * 2)
          .clamp(0.0, double.infinity)
          .toDouble(),
    );
  }

  double _extent(BuildContext context) =>
      56.0 *
      MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0).toDouble();

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _extent(context),
    child: ListView.builder(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      itemExtent: _extent(context),
      itemCount: widget.first.total,
      itemBuilder: (context, index) {
        final descending = widget.first.total - 1 - index;
        final page = descending ~/ 20 + 1;
        final local = descending % 20;
        return Consumer(
          builder: (context, ref, _) {
            final result = page == 1
                ? null
                : ref.watch(episodePageProvider((widget.seasonId, page)));
            final items = page == 1
                ? widget.first.items
                : result?.asData?.value.value.items;
            final item = items != null && local < items.length
                ? items[local]
                : null;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: item != null
                  ? _NumberTile(
                      label: item.number == item.number.toInt()
                          ? '${item.number.toInt()}'
                          : '${item.number}',
                      selected: item.id == widget.activeId,
                      onTap: item.id == widget.activeId
                          ? () {}
                          : () => context.pushReplacement(
                              AppRoutes.episode(item.id),
                            ),
                      semanticLabel: 'Episode ${item.number}',
                    )
                  : result?.hasError == true
                  ? IconButton(
                      tooltip: 'Retry episodes',
                      onPressed: () => ref.invalidate(
                        episodePageProvider((widget.seasonId, page)),
                      ),
                      icon: const Icon(Icons.refresh),
                    )
                  : const Center(
                      child: SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
            );
          },
        );
      },
    ),
  );
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.semanticLabel,
  });
  final String label;
  final String? semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    label: semanticLabel ?? label,
    button: true,
    excludeSemantics: true,
    onTap: onTap,
    child: AppPressEffect(
      enabled: true,
      pressedScale: 0.94,
      child: AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.selection),
      curve: AppMotion.curve,
      decoration: BoxDecoration(color: selected ? AppColors.primary : AppColors.elevatedSurface, borderRadius: BorderRadius.circular(AppRadius.small)),
      child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.small),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
      ),
      ),
    ),
  );
}
