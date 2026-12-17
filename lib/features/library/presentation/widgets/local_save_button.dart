import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/feedback/app_feedback.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../application/local_saved.dart';

class LocalSaveButton extends ConsumerWidget {
  const LocalSaveButton({super.key, required this.anime, this.compact = false});
  final Anime anime;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(localSavedProvider);
    final selected =
        saved.asData?.value.any((item) => item.id == anime.id) ?? false;
    return IconButton(
      tooltip: selected
          ? 'Remove ${anime.title} from Saved'
          : 'Save ${anime.title}',
      icon: compact
          ? Container(
              key: const ValueKey('compact-save-circle'),
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                selected ? Icons.bookmark : Icons.bookmark_border,
                size: 16,
                color: Colors.white,
              ),
            )
          : Icon(
              selected ? Icons.bookmark : Icons.bookmark_border,
              color: Colors.white,
            ),
      onPressed: saved.isLoading
          ? null
          : () async {
              if (saved.hasError) {
                ref.invalidate(savedStoreProvider);
                ref.invalidate(localSavedProvider);
                AppFeedback.showMessage(context, 'Retrying device storage');
                return;
              }
              try {
                await ref.read(localSavedProvider.notifier).toggle(anime);
              } catch (_) {
                if (context.mounted) {
                  AppFeedback.showMessage(
                    context,
                    'Unable to update saved anime',
                  );
                }
              }
            },
    );
  }
}
