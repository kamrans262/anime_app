import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'api_failure.dart';
import 'json_contract.dart';

final apiGatewayProvider = Provider<ApiGateway>(
  (ref) => ApiGateway(ref.watch(apiClientProvider)),
);

/// Only relative, same-origin paths. Tokens are explicit and never sent to public routes.
final class ApiGateway {
  ApiGateway(this._dio);
  final Dio _dio;
  DateTime? _blockedUntil;

  Future<Object?> request(
    String path, {
    String method = 'GET',
    Json? query,
    Json? body,
    String? token,
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.tryParse(path);
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        path.startsWith('/') ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.any((s) => s == '..' || s == '.')) {
      throw ArgumentError('API paths must be relative.');
    }
    final blocked = _blockedUntil;
    if (blocked != null && DateTime.now().isBefore(blocked)) {
      throw ApiFailure(
        FailureKind.rateLimited,
        'Too many requests. Try again later.',
        retryAfter: blocked.difference(DateTime.now()),
      );
    }
    try {
      final response = await _dio.request<Object?>(
        path,
        queryParameters: query,
        data: body,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          followRedirects: false,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      return response.data;
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      if (failure.kind == FailureKind.rateLimited) {
        _blockedUntil = DateTime.now().add(
          failure.retryAfter ?? const Duration(minutes: 1),
        );
      }
      throw failure;
    }
  }
}
