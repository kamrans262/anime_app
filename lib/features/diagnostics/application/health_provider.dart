import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/api_health_service.dart';

final apiHealthServiceProvider = Provider<ApiHealthService>((ref) {
  return ApiHealthService(ref.watch(apiClientProvider));
});

final apiHealthProvider = FutureProvider.autoDispose<ApiHealth>(
  (ref) async {
    final cancelToken = CancelToken();
    ref.onDispose(() => cancelToken.cancel());
    return ref.watch(apiHealthServiceProvider).check(cancelToken: cancelToken);
  },
  retry: (retryCount, error) => null,
);
