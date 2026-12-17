import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'responsive_container.dart';

/// Shell branches share the same margins and scroll-safe layout.
class TabContent extends StatelessWidget {
  const TabContent({
    super.key,
    required this.child,
    required this.storageKey,
    this.onRefresh,
  });
  final Widget child;
  final String storageKey;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scroll = SingleChildScrollView(
      key: PageStorageKey(storageKey),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: ResponsiveContainer(child: child),
    );
    return SafeArea(
      top: false,
      child: onRefresh == null
          ? scroll
          : RefreshIndicator(onRefresh: onRefresh!, child: scroll),
    );
  }
}
