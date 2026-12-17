import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/branding/brand_logo.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/inputs/app_password_field.dart';
import '../../../shared/widgets/inputs/app_text_field.dart';
import '../../../shared/widgets/layout/app_header.dart';
import '../../../shared/widgets/layout/app_scaffold.dart';
import '../application/auth_controller.dart';
import '../data/auth_repository.dart';
import '../domain/account_validation.dart';

enum _Mode { signIn, register, recovery }

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, required this.returnTo});
  final String returnTo;
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  _Mode _mode = _Mode.signIn;
  bool _busy = false;
  Object? _error;
  bool _sent = false;

  @override
  void dispose() {
    for (final controller in [_email, _name, _password, _confirmation]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _switch(_Mode mode) {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    _password.clear();
    _confirmation.clear();
    setState(() {
      _mode = mode;
      _error = null;
      _sent = false;
    });
  }

  Future<void> _submit() async {
    if (_busy ||
        ref.read(authProvider).isLoading ||
        _form.currentState?.validate() != true) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _sent = false;
    });
    try {
      final auth = ref.read(authProvider.notifier);
      switch (_mode) {
        case _Mode.recovery:
          await ref.read(authRepositoryProvider).forgotPassword(_email.text);
          if (mounted) setState(() => _sent = true);
          return;
        case _Mode.register:
          await auth.register(
            name: _name.text,
            email: _email.text,
            password: _password.text,
            confirmation: _confirmation.text,
          );
        case _Mode.signIn:
          await auth.login(email: _email.text, password: _password.text);
      }
      if (!mounted) return;
      final error = ref.read(authProvider).error;
      if (error != null) throw error;
      if (ref.read(memberScopeProvider) == null) return;
      final target = AppRoutes.safeDestination(widget.returnTo);
      if (context.canPop()) {
        context.pushReplacement(target);
      } else {
        context.go(target);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final busy = _busy || auth.isLoading;
    final title = switch (_mode) {
      _Mode.signIn => 'Sign in',
      _Mode.register => 'Create account',
      _Mode.recovery => 'Reset password',
    };
    final error = _error;
    return AppScaffold(
      header: AppHeader(title: title),
      maxWidth: AppSizes.formMax,
      body: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: BrandLogo(width: 220)),
            const SizedBox(height: AppSpacing.xl),
            if (_mode == _Mode.register) ...[
              AppTextField(
                label: 'Name',
                controller: _name,
                validator: AccountValidation.name,
                maxLength: 100,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              label: 'Email',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: AccountValidation.email,
              maxLength: 254,
            ),
            if (_mode != _Mode.recovery) ...[
              const SizedBox(height: AppSpacing.md),
              AppPasswordField(
                label: 'Password',
                controller: _password,
                validator: (value) => AccountValidation.password(
                  value,
                  creating: _mode == _Mode.register,
                ),
                onSubmitted: _mode == _Mode.signIn ? (_) => _submit() : null,
              ),
            ],
            if (_mode == _Mode.register) ...[
              const SizedBox(height: AppSpacing.md),
              AppPasswordField(
                label: 'Confirm password',
                controller: _confirmation,
                validator: (value) =>
                    AccountValidation.confirmation(value, _password.text),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text('Use at least 12 characters, up to 72 UTF-8 bytes.'),
            ],
            if (error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                error is ApiFailure
                    ? (error.fields.values
                              .expand((messages) => messages)
                              .firstOrNull ??
                          error.message)
                    : 'Unable to complete the request. Please retry.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_sent) ...[
              const SizedBox(height: AppSpacing.md),
              const Text(
                'If eligible, a reset link will be sent. Check your email and follow the link on the website.',
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: _mode == _Mode.recovery ? 'Send reset link' : title,
              fullWidth: true,
              isLoading: busy,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (_mode == _Mode.signIn) ...[
              AppButton(
                label: 'Create account',
                variant: AppButtonVariant.outlined,
                onPressed: busy ? null : () => _switch(_Mode.register),
              ),
              AppButton(
                label: 'Forgot password?',
                variant: AppButtonVariant.text,
                onPressed: busy ? null : () => _switch(_Mode.recovery),
              ),
            ] else
              AppButton(
                label: 'Back to sign in',
                variant: AppButtonVariant.text,
                onPressed: busy ? null : () => _switch(_Mode.signIn),
              ),
            AppButton(
              label: 'Continue as guest',
              variant: AppButtonVariant.text,
              onPressed: busy ? null : () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }
}
