import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../branding/brand_logo.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key, this.title, this.actions = const []});

  final String? title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: title == null ? const BrandLogo(width: 150) : Text(title!),
    actions: actions,
    titleSpacing: AppSpacing.lg,
  );
}
