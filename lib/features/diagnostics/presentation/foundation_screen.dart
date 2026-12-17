import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../application/health_provider.dart';

/// Temporary Phase 1 verification surface, replaced by the application shell.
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
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Phase 1 · Foundation',
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  health.when(
                    data: (status) => Text(
                      'Connected to ${status.name} API ${status.version}',
                      textAlign: TextAlign.center,
                    ),
                    error: (error, stack) => const Text(
                      'Unable to connect to the API. Check your connection and retry.',
                      textAlign: TextAlign.center,
                    ),
                    loading: () => const CircularProgressIndicator(
                      semanticsLabel: 'Checking API connection',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: health.isLoading
                        ? null
                        : () => ref.invalidate(apiHealthProvider),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Check connection'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
