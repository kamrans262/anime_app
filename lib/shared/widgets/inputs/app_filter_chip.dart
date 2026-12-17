import 'package:material_ui/material_ui.dart';

import '../../animations/app_press_effect.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) => AppPressEffect(
    enabled: onSelected != null,
    child: FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
    ),
  );
}
