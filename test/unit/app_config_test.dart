import 'package:anime_app/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes the API path for relative requests', () {
    final config = AppConfig(
      environment: AppEnvironment.production,
      baseUrl: 'https://example.com/api/v1',
    );
    expect(config.apiBaseUrl.toString(), 'https://example.com/api/v1/');
    expect(config.apiBaseUrl.resolve('status').path, '/api/v1/status');
  });

  test('rejects production HTTP', () {
    expect(
      () => AppConfig(
        environment: AppEnvironment.production,
        baseUrl: 'http://example.com/api/v1',
      ),
      throwsFormatException,
    );
  });

  test('rejects embedded credentials and an invalid API path', () {
    for (final url in [
      'https://user:secret@example.com/api/v1',
      'https://example.com/',
      'https://example.com/api/v1?token=secret',
    ]) {
      expect(
        () => AppConfig(environment: AppEnvironment.production, baseUrl: url),
        throwsFormatException,
      );
    }
  });

  test('allows local HTTP configuration only in development', () {
    final config = AppConfig(
      environment: AppEnvironment.development,
      baseUrl: 'http://10.0.2.2:8000/api/v1',
    );
    expect(config.apiBaseUrl.scheme, 'http');
  });
}
