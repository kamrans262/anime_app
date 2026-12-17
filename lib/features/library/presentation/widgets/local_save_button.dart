import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/animations/app_press_effect.dart';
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
    final glyph = AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.selection),
      switchInCurve: AppMotion.curve,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: FadeTransition(opacity: animation, child: child)),
      child: Icon(selected ? Icons.bookmark : Icons.bookmark_border, key: ValueKey(selected), color: Colors.white, size: compact ? 16 : 24),
    );
    return AppPressEffect(
      enabled: !saved.isLoading,
      pressedScale: 0.92,
      child: IconButton(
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
              child: glyph,
            )
          : glyph,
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
                if (context.mounted) {
                  final updated = ref.read(localSavedProvider).asData?.value.any((item) => item.id == anime.id);
                  if (updated != null && updated != selected) {
                    HapticFeedback.selectionClick();
                  }
                }
              } catch (_) {
                if (context.mounted) {
                  AppFeedback.showMessage(
                    context,
                    'Unable to update saved anime',
                  );
                }
              }
            },
      ),
    );
  }
}
