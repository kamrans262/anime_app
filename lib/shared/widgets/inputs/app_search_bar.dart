import 'package:material_ui/material_ui.dart';

import '../branding/brand_icon.dart';
import '../buttons/app_icon_button.dart';
import 'app_text_field.dart';

class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: 'Search anime',
    maxLength: 100,
    controller: controller,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    textInputAction: TextInputAction.search,
    leading: const BrandIcon(BrandGlyph.search),
    trailing: ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, child) => value.text.isEmpty
          ? const SizedBox.shrink()
          : AppIconButton(
              icon: const Icon(Icons.clear),
              tooltip: 'Clear search',
              onPressed: () {
                controller.clear();
                onChanged?.call('');
              },
            ),
    ),
  );
}
