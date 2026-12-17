import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../dev/design_system/showcase_screen.dart';
import '../../../shared/widgets/branding/brand_logo.dart';
import '../../../shared/widgets/buttons/app_button.dart';
import '../../../shared/widgets/layout/responsive_container.dart';
import '../../../shared/widgets/states/app_state_view.dart';
import '../application/health_provider.dart';

/// Temporary verification surface until the application shell is implemented.
class FoundationScreen extends ConsumerWidget {
  const FoundationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(apiHealthProvider);
    return Scaffold(
      appBar: AppBar(title: const Text(AppConfig.appName)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ResponsiveContainer(
              maxWidth: AppSizes.formMax,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandLogo(width: 240),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Application foundation',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  health.when(
                    data: (status) => Text(
                      'Connected to ${status.name} API ${status.version}',
                      textAlign: TextAlign.center,
                    ),
                    error: (error, stack) => const AppStateView(
                      state: AppViewState.error,
                      title: 'Unable to connect',
                      message: 'Check your connection and retry.',
                    ),
                    loading: () => const AppStateView(
                      state: AppViewState.loading,
                      title: 'Checking API connection',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: 'Check connection',
                    icon: const Icon(Icons.refresh),
                    fullWidth: true,
                    onPressed: health.isLoading
                        ? null
                        : () => ref.invalidate(apiHealthProvider),
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppButton(
                      label: 'Open design system',
                      variant: AppButtonVariant.outlined,
                      fullWidth: true,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DesignSystemShowcase(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
