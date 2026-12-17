import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../shared/animations/app_entrance.dart';
import '../../features/catalog/presentation/widgets/episode_card.dart';
import '../../features/catalog/presentation/widgets/season_card.dart';
import '../../shared/widgets/inputs/app_filter_chip.dart';
import '../../shared/widgets/layout/app_header.dart';
import '../../shared/widgets/layout/app_scaffold.dart';
import '../../features/catalog/presentation/widgets/anime_card.dart';
import '../../shared/widgets/branding/brand_icon.dart';
import '../../shared/widgets/branding/brand_logo.dart';
import '../../shared/widgets/buttons/app_button.dart';
import '../../shared/widgets/buttons/app_icon_button.dart';
import '../../shared/widgets/feedback/app_feedback.dart';
import '../../shared/widgets/indicators/app_badge.dart';
import '../../shared/widgets/inputs/app_text_field.dart';
import '../../shared/widgets/layout/section_header.dart';
import '../../shared/widgets/states/app_skeleton.dart';
import '../../shared/widgets/states/app_skeleton_pulse.dart';
import '../../shared/widgets/states/app_state_view.dart';

class DesignSystemShowcase extends StatefulWidget {
  const DesignSystemShowcase({super.key});

  @override
  State<DesignSystemShowcase> createState() => _DesignSystemShowcaseState();
}

class _DesignSystemShowcaseState extends State<DesignSystemShowcase> {
  AppViewState _state = AppViewState.empty;
  bool _selected = false;

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppHeader(title: 'Design system'),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppEntrance(child: Center(child: BrandLogo(width: 240))),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Discover another world.',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const Text('Developer-only component preview.'),
        const SectionHeader(title: 'Brand colors'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final color in [
              AppColors.background,
              AppColors.surface,
              AppColors.elevatedSurface,
              AppColors.primary,
              AppColors.highlight,
              AppColors.gold,
              AppColors.text,
            ])
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.small),
                  border: Border.all(color: AppColors.border),
                ),
              ),
          ],
        ),
        const SectionHeader(title: 'Buttons'),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final variant in AppButtonVariant.values)
              AppButton(
                label: variant.name,
                variant: variant,
                icon: const BrandIcon(BrandGlyph.play, size: 18),
                onPressed: () => AppFeedback.showMessage(context, variant.name),
              ),
            const AppButton(label: 'Loading', onPressed: null, isLoading: true),
            const AppButton(label: 'Disabled', onPressed: null),
          ],
        ),
        const SectionHeader(title: 'Icons and inputs'),
        Wrap(
          children: [
            for (final glyph in BrandGlyph.values)
              AppIconButton(
                icon: BrandIcon(glyph),
                tooltip: glyph.name,
                onPressed: () => AppFeedback.showMessage(context, glyph.name),
              ),
          ],
        ),
        const AppTextField(
          label: 'Search anime',
          leading: BrandIcon(BrandGlyph.search),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            AppFilterChip(
              label: 'Fantasy',
              selected: _selected,
              onSelected: (value) => setState(() => _selected = value),
            ),
            const AppBadge('Ongoing', accent: true),
            const AppBadge('HD'),
          ],
        ),
        const SectionHeader(title: 'Feedback'),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            AppButton(
              label: 'Dialog',
              onPressed: () async {
                final result = await AppFeedback.confirm(
                  context,
                  title: 'Remove bookmark?',
                  message: 'This is a development preview.',
                  destructive: true,
                );
                if (context.mounted) {
                  AppFeedback.showMessage(
                    context,
                    result ? 'Confirmed' : 'Cancelled',
                  );
                }
              },
            ),
            AppButton(
              label: 'Bottom sheet',
              variant: AppButtonVariant.outlined,
              onPressed: () => AppFeedback.sheet<void>(
                context,
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Text('Reusable bottom sheet'),
                ),
              ),
            ),
          ],
        ),
        const SectionHeader(title: 'Screen states'),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final state in AppViewState.values)
              ChoiceChip(
                label: Text(state.name),
                selected: _state == state,
                onSelected: (_) => setState(() => _state = state),
              ),
          ],
        ),
        AppStateView(
          state: _state,
          title: _state.name,
          message: 'Component preview',
          actionLabel: 'Retry',
          onAction: () => setState(() => _state = AppViewState.empty),
        ),
        const SectionHeader(title: 'Catalog card preview'),
        const SizedBox(
          height: 210,
          width: 140,
          child: AnimeCard(title: 'Example title'),
        ),
        const EpisodeCard(
          title: 'Episode preview',
          subtitle: 'Component sample',
          progress: 0.4,
        ),
        const SeasonCard(title: 'Season preview', subtitle: 'Component sample'),
        const SectionHeader(title: 'Poster skeletons'),
        const AppSkeletonPulse(
          child: Row(
            children: [
              Expanded(child: AppSkeleton()),
              SizedBox(width: AppSpacing.md),
              Expanded(child: AppSkeleton()),
              SizedBox(width: AppSpacing.md),
              Expanded(child: AppSkeleton()),
            ],
          ),
        ),
      ],
    ),
  );
}
