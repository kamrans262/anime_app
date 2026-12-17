import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'responsive_container.dart';

/// Standard safe, scrollable page shell. Route state belongs to the caller.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.body,
    this.header,
    this.bottomNavigationBar,
    this.scrollable = true,
    this.maxWidth = AppSizes.contentMax,
  });

  final Widget body;
  final PreferredSizeWidget? header;
  final Widget? bottomNavigationBar;
  final bool scrollable;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final content = ResponsiveContainer(maxWidth: maxWidth, child: body);
    return Scaffold(
      appBar: header,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        child: scrollable
            ? SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: content,
              )
            : content,
      ),
    );
  }
}
