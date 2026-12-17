import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';

class SavedContentNotice extends StatelessWidget {
  const SavedContentNotice({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: AppSpacing.md),
    child: Row(
      children: [
        Icon(Icons.cloud_off_outlined, color: AppColors.gold, size: 20),
        SizedBox(width: AppSpacing.sm),
        Expanded(child: Text('Showing saved content. Pull to refresh.')),
      ],
    ),
  );
}
