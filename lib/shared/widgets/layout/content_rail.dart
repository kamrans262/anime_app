import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';

/// Lazy horizontal content section; each item shares a predictable extent.
class ContentRail extends StatelessWidget {
  const ContentRail({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.itemWidth,
    required this.height,
  });
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double itemWidth, height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (context, index) =>
          SizedBox(width: itemWidth, child: itemBuilder(context, index)),
    ),
  );
}
