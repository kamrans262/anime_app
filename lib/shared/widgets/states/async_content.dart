import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_failure.dart';
import 'app_state_view.dart';

class AsyncContent<T> extends StatelessWidget {
  const AsyncContent({
    super.key,
    required this.value,
    required this.builder,
    required this.onRetry,
  });
  final AsyncValue<T> value;
  final Widget Function(T) builder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () =>
        const AppStateView(state: AppViewState.loading, title: 'Loading'),
    error: (error, stack) => AppStateView(
      state: error is ApiFailure && error.kind == FailureKind.offline
          ? AppViewState.offline
          : AppViewState.error,
      title: 'Unable to load',
      message: error is ApiFailure ? error.message : 'Please try again.',
      actionLabel: 'Retry',
      onAction: onRetry,
    ),
  );
}
