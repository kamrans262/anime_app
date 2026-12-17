import 'package:dio/dio.dart';

enum FailureKind {
  offline,
  timeout,
  unauthorized,
  forbidden,
  missing,
  validation,
  rateLimited,
  server,
  invalidResponse,
  cancelled,
  unknown,
}

final class ApiFailure implements Exception {
  const ApiFailure(
    this.kind,
    this.message, {
    this.fields = const {},
    this.retryAfter,
  });
  final FailureKind kind;
  final String message;
  final Map<String, List<String>> fields;
  final Duration? retryAfter;

  bool get canUseStale => const {
    FailureKind.offline,
    FailureKind.timeout,
    FailureKind.server,
    FailureKind.rateLimited,
  }.contains(kind);

  factory ApiFailure.fromDio(DioException e) {
    final code = e.response?.statusCode ?? 0;
    if (e.type == DioExceptionType.cancel) {
      return const ApiFailure(FailureKind.cancelled, 'Request cancelled.');
    }
    if (e.type == DioExceptionType.connectionError) {
      return const ApiFailure(
        FailureKind.offline,
        'Check your internet connection.',
      );
    }
    if ({
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    }.contains(e.type)) {
      return const ApiFailure(FailureKind.timeout, 'The request timed out.');
    }
    if (code == 422) {
      final data = e.response?.data;
      final errors = data is Map ? data['errors'] : null;
      final fields = <String, List<String>>{};
      if (errors is Map) {
        for (final entry in errors.entries) {
          if (entry.key is String && entry.value is List) {
            fields[entry.key as String] = List.unmodifiable(
              (entry.value as List).whereType<String>(),
            );
          }
        }
      }
      return ApiFailure(
        FailureKind.validation,
        'Check the highlighted fields.',
        fields: Map.unmodifiable(fields),
      );
    }
    if (code == 429) {
      final seconds = int.tryParse(
        e.response?.headers.value('retry-after') ?? '',
      );
      return ApiFailure(
        FailureKind.rateLimited,
        'Too many requests. Try again later.',
        retryAfter: Duration(seconds: (seconds ?? 60).clamp(1, 3600).toInt()),
      );
    }
    return switch (code) {
      401 => const ApiFailure(FailureKind.unauthorized, 'Sign in again.'),
      403 => const ApiFailure(
        FailureKind.forbidden,
        'This action is unavailable.',
      ),
      404 => const ApiFailure(
        FailureKind.missing,
        'This content is unavailable.',
      ),
      >= 500 => const ApiFailure(
        FailureKind.server,
        'The service is temporarily unavailable.',
      ),
      _ => const ApiFailure(
        FailureKind.unknown,
        'Unable to complete the request.',
      ),
    };
  }

  @override
  String toString() => message;
}
