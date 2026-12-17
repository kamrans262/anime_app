import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';

class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = AppSizes.posterRatio,
    this.captionHeight = 64,
  });
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double aspectRatio, captionHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - AppSpacing.md) / 2;
      final scale = MediaQuery.textScalerOf(context)
          .scale(1)
          .clamp(1.0, 3.0)
          .toDouble();
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: AppSpacing.md,
          mainAxisSpacing: AppSpacing.md,
          mainAxisExtent: width / aspectRatio + captionHeight * scale,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      );
    },
  );
}
