import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../buttons/app_button.dart';

class PageControls extends StatelessWidget {
  const PageControls({
    super.key,
    required this.current,
    required this.last,
    required this.onChanged,
  });
  final int current, last;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => current <= 1 && last <= 1
      ? const SizedBox.shrink()
      : Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            AppButton(
              label: 'Previous',
              variant: AppButtonVariant.outlined,
              onPressed: current > 1 ? () => onChanged(current - 1) : null,
            ),
            Text('$current / $last'),
            AppButton(
              label: 'Next',
              onPressed: current < last ? () => onChanged(current + 1) : null,
            ),
          ],
        );
}
