import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/network/api_failure.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/feedback/app_feedback.dart';
import '../../../../shared/widgets/inputs/app_password_field.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/domain/account_validation.dart';
import '../../../auth/domain/member.dart';

class AccountSettings extends ConsumerStatefulWidget {
  const AccountSettings({super.key, required this.member});
  final Member member;
  @override
  ConsumerState<AccountSettings> createState() => _AccountSettingsState();
}

class _AccountSettingsState extends ConsumerState<AccountSettings> {
  bool _busy = false;
  Future<void> _run(Future<void> Function() request, String message) async {
    if (_busy) return;
    final scope = ref.read(memberScopeProvider);
    setState(() => _busy = true);
    try {
      await request();
      if (mounted && ref.read(memberScopeProvider) == scope) {
        AppFeedback.showMessage(context, message);
      }
    } catch (error) {
      if (mounted) {
        AppFeedback.showMessage(
          context,
          error is ApiFailure
              ? (error.fields.values
                        .expand((messages) => messages)
                        .firstOrNull ??
                    error.message)
              : 'Unable to update account',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editName() async {
    final scope = ref.read(memberScopeProvider);
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _AccountForm(name: widget.member.name),
    );
    if (name == null || !mounted || ref.read(memberScopeProvider) != scope) {
      return;
    }
    await _run(
      () => ref.read(authProvider.notifier).updateName(name),
      'Profile updated',
    );
  }

  Future<void> _password() async {
    final scope = ref.read(memberScopeProvider);
    final result = await showDialog<(String, String, String)>(
      context: context,
      builder: (_) => const _AccountForm(),
    );
    if (result == null || !mounted || ref.read(memberScopeProvider) != scope) {
      return;
    }
    final router = GoRouter.of(context);
    final controller = ref.read(authProvider.notifier);
    await _run(() async {
      await controller.changePassword(result.$1, result.$2, result.$3);
      if (mounted && ref.read(memberScopeProvider) == null) {
        router.go(AppRoutes.loginFor(AppRoutes.profile));
      }
    }, 'Password changed. Sign in again.');
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(member.name, style: Theme.of(context).textTheme.headlineSmall),
        Text(member.email),
        const SizedBox(height: AppSpacing.sm),
        Text(member.emailVerified ? 'Email verified' : 'Email not verified'),
        if (!member.emailVerified)
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'Resend verification',
                variant: AppButtonVariant.text,
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref
                            .read(authProvider.notifier)
                            .resendVerification(),
                        'Verification request sent. Check your email.',
                      ),
              ),
              AppButton(
                label: 'Check verification',
                variant: AppButtonVariant.text,
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => ref.read(authProvider.notifier).refreshMember(),
                        'Account refreshed',
                      ),
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: const Text('Edit name'),
          onTap: _busy ? null : _editName,
        ),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change password'),
          onTap: _busy ? null : _password,
        ),
        if (_busy) const LinearProgressIndicator(),
      ],
    );
  }
}

class _AccountForm extends StatefulWidget {
  const _AccountForm({this.name});
  final String? name;
  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  @override
  void dispose() {
    for (final c in [_name, _current, _password, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.name != null ? 'Edit name' : 'Change password'),
    content: Form(
      key: _form,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.name != null)
              AppTextField(
                label: 'Name',
                controller: _name,
                maxLength: 100,
                validator: AccountValidation.name,
              )
            else ...[
              AppPasswordField(
                label: 'Current password',
                controller: _current,
                validator: AccountValidation.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppPasswordField(
                label: 'New password',
                controller: _password,
                validator: (value) =>
                    AccountValidation.password(value, creating: true),
              ),
              const SizedBox(height: AppSpacing.md),
              AppPasswordField(
                label: 'Confirm password',
                controller: _confirmation,
                validator: (value) =>
                    AccountValidation.confirmation(value, _password.text),
              ),
              const Text(
                'Changing your password signs you out of all sessions.',
              ),
            ],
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
      AppButton(
        label: 'Save',
        onPressed: () {
          if (_form.currentState?.validate() != true) return;
          if (widget.name != null) {
            Navigator.pop(context, _name.text.trim());
          } else {
            Navigator.pop(context, (
              _current.text,
              _password.text,
              _confirmation.text,
            ));
          }
        },
      ),
    ],
  );
}
