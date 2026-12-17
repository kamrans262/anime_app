import 'package:anime_app/features/diagnostics/data/api_health_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the Laravel health contract', () {
    final result = ApiHealth.fromJson({
      'data': {'name': 'Donghua4All', 'api_version': 'v1', 'status': 'ok'},
    });
    expect(result.name, 'Donghua4All');
    expect(result.version, 'v1');
  });

  test('rejects a malformed or unsupported health response', () {
    for (final response in [
      null,
      {'status': 'ok'},
      {
        'data': {'name': 'Donghua4All', 'api_version': 'v2', 'status': 'ok'},
      },
    ]) {
      expect(() => ApiHealth.fromJson(response), throwsFormatException);
    }
  });
}
