import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/feedback/app_feedback.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../application/local_saved.dart';

class LocalSaveButton extends ConsumerWidget {
  const LocalSaveButton({super.key, required this.anime});
  final Anime anime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(localSavedProvider);
    final selected = saved.asData?.value.any((item) => item.id == anime.id) ?? false;
    return IconButton(
      tooltip: selected ? 'Remove ${anime.title} from Saved' : 'Save ${anime.title}',
      icon: Icon(selected ? Icons.bookmark : Icons.bookmark_border, color: Colors.white),
      onPressed: saved.isLoading ? null : () async {
        if (saved.hasError) {
          ref.invalidate(savedStoreProvider);
          ref.invalidate(localSavedProvider);
          AppFeedback.showMessage(context, 'Retrying device storage');
          return;
        }
        try {
          await ref.read(localSavedProvider.notifier).toggle(anime);
        } catch (_) {
          if (context.mounted) AppFeedback.showMessage(context, 'Unable to update saved anime');
        }
      },
    );
  }
}
