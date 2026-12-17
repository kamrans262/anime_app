import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/app_feedback.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../library/application/library_providers.dart';
import '../../../library/domain/library_models.dart';

class WatchProgress extends ConsumerStatefulWidget {
  const WatchProgress({super.key, required this.episodeId});
  final int episodeId;
  @override
  ConsumerState<WatchProgress> createState() => _WatchProgressState();
}

class _WatchProgressState extends ConsumerState<WatchProgress> {
  bool _busy = false;

  Future<void> _edit(WatchEntry? current) async {
    if (_busy) return;
    final scope = ref.read(memberScopeProvider);
    if (scope == null) {
      context.pushReplacement(
        AppRoutes.loginFor(AppRoutes.episode(widget.episodeId)),
      );
      return;
    }
    final result = await showDialog<_Progress>(
      context: context,
      builder: (_) => _ProgressDialog(current: current),
    );
    if (result == null || !mounted || ref.read(memberScopeProvider) != scope) {
      return;
    }
    final actions = ref.read(libraryActionsProvider);
    if (actions == null) return;
    setState(() => _busy = true);
    try {
      await actions.progress(
        widget.episodeId,
        position: result.position,
        duration: result.duration,
        completed: result.completed,
      );
      if (mounted) AppFeedback.showMessage(context, 'Watch progress saved');
    } catch (_) {
      if (mounted) AppFeedback.showMessage(context, 'Unable to save progress');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = ref.watch(memberScopeProvider);
    // Keep the scoped actions alive while the dialog or save request is active.
    if (scope != null) ref.watch(libraryActionsProvider);
    final entry = scope == null
        ? null
        : ref
              .watch(historyProvider)
              ?.asData
              ?.value
              .items
              .where((item) => item.episodeId == widget.episodeId)
              .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (entry != null)
          Text(
            entry.completed
                ? 'Marked as watched'
                : 'Saved position: ${entry.position ~/ 60}m ${entry.position % 60}s',
          ),
        AppButton(
          label: scope == null
              ? 'Sign in to save progress'
              : 'Save watch progress',
          variant: AppButtonVariant.secondary,
          isLoading: _busy,
          onPressed: () => _edit(entry),
        ),
        if (scope != null)
          const Text(
            'Enter your actual position or mark this episode watched. Embedded providers may not expose playback time.',
          ),
      ],
    );
  }
}

final class _Progress {
  const _Progress(this.position, this.duration, this.completed);
  final int position;
  final int? duration;
  final bool completed;
}

class _ProgressDialog extends StatefulWidget {
  const _ProgressDialog({required this.current});
  final WatchEntry? current;
  @override
  State<_ProgressDialog> createState() => _ProgressDialogState();
}

class _ProgressDialogState extends State<_ProgressDialog> {
  final _form = GlobalKey<FormState>();
  late final _position = TextEditingController(
    text: '${widget.current?.position ?? 0}',
  );
  late final _duration = TextEditingController(
    text: widget.current?.duration?.toString() ?? '',
  );
  late bool _completed = widget.current?.completed ?? false;

  @override
  void dispose() {
    _position.dispose();
    _duration.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState?.validate() != true) return;
    Navigator.pop(
      context,
      _Progress(
        int.parse(_position.text.trim()),
        int.tryParse(_duration.text.trim()),
        _completed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Watch progress'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: 'Position (seconds)',
              controller: _position,
              keyboardType: TextInputType.number,
              validator: (text) {
                final value = int.tryParse(text?.trim() ?? '');
                return value == null || value < 0 || value > 604800
                    ? 'Enter 0–604800 seconds'
                    : null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Duration (optional, seconds)',
              controller: _duration,
              keyboardType: TextInputType.number,
              validator: (text) {
                if (text?.trim().isEmpty ?? true) return null;
                final duration = int.tryParse(text!.trim());
                final position = int.tryParse(_position.text.trim()) ?? 0;
                return duration == null ||
                        duration < 1 ||
                        duration > 604800 ||
                        duration < position
                    ? 'Enter a valid duration ≥ position'
                    : null;
              },
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as watched'),
              value: _completed,
              onChanged: (value) => setState(() => _completed = value ?? false),
            ),
          ],
        ),
      ),
    ),
    actions: [
      AppButton(
        label: 'Cancel',
        variant: AppButtonVariant.text,
        onPressed: () => Navigator.pop(context),
      ),
      AppButton(label: 'Save', onPressed: _save),
    ],
  );
}
