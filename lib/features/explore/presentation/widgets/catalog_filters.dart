import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/inputs/app_filter_chip.dart';
import '../../../catalog/application/catalog_providers.dart';
import '../../../catalog/domain/catalog_models.dart';

class CatalogFilters extends ConsumerWidget {
  const CatalogFilters({
    super.key,
    required this.filter,
    required this.onChanged,
  });
  final CatalogFilter filter;
  final ValueChanged<CatalogFilter> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genres = ref.watch(genresProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Status', style: Theme.of(context).textTheme.labelLarge),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final status in const <String?>[
              null,
              'ongoing',
              'completed',
              'upcoming',
            ])
              AppFilterChip(
                label: status == null
                    ? 'All'
                    : '${status[0].toUpperCase()}${status.substring(1)}',
                selected: filter.status == status,
                onSelected: (_) => onChanged(
                  CatalogFilter(
                    query: filter.query,
                    status: status,
                    type: filter.type,
                    genre: filter.genre,
                  ),
                ),
              ),
          ],
        ),
        Text('Format', style: Theme.of(context).textTheme.labelLarge),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final type in const <String?>[null, 'series', 'movie'])
              AppFilterChip(
                label: type == null
                    ? 'Any format'
                    : type == 'series'
                    ? 'Series'
                    : 'Movie',
                selected: filter.type == type,
                onSelected: (_) => onChanged(
                  CatalogFilter(
                    query: filter.query,
                    status: filter.status,
                    type: type,
                    genre: filter.genre,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('Genre', style: Theme.of(context).textTheme.labelLarge),
        genres.when(
          data: (result) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppFilterChip(
                  label: 'All genres',
                  selected: filter.genre == null,
                  onSelected: (_) => onChanged(
                    CatalogFilter(
                      query: filter.query,
                      status: filter.status,
                      type: filter.type,
                    ),
                  ),
                ),
                for (final genre in result.value)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.sm),
                    child: AppFilterChip(
                      label: genre.name,
                      selected: filter.genre == genre.slug,
                      onSelected: (_) => onChanged(
                        CatalogFilter(
                          query: filter.query,
                          status: filter.status,
                          type: filter.type,
                          genre: genre.slug,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          loading: () => const LinearProgressIndicator(),
          error: (_, _) => TextButton(
            onPressed: () => ref.invalidate(genresProvider),
            child: const Text('Retry genres'),
          ),
        ),
      ],
    );
  }
}
