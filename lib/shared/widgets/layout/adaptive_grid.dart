import 'package:material_ui/material_ui.dart';

import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_tokens.dart';

/// A lazy sliver grid. Its parent should be a CustomScrollView.
class AdaptiveSliverGrid extends StatelessWidget {
  const AdaptiveSliverGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minCardWidth = 140,
    this.aspectRatio = AppSizes.posterRatio,
    this.captionHeight = 0,
  });
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double minCardWidth;
  final double aspectRatio;
  final double captionHeight;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) => SliverGrid(
      delegate: SliverChildBuilderDelegate(itemBuilder, childCount: itemCount),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: AppBreakpoints.columns(
          constraints.crossAxisExtent,
          minCardWidth: minCardWidth,
        ),
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: aspectRatio,
        mainAxisExtent: captionHeight == 0
            ? null
            : _extent(context, constraints.crossAxisExtent),
      ),
    ),
  );
  double _extent(BuildContext context, double width) {
    final count = AppBreakpoints.columns(width, minCardWidth: minCardWidth);
    final cardWidth = (width - (count - 1) * AppSpacing.md) / count;
    return cardWidth / aspectRatio +
        captionHeight *
            MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0);
  }
}
