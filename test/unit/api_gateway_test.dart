import 'package:anime_app/core/network/api_gateway.dart';
import 'package:anime_app/core/network/api_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('private tokens stay on explicit same-origin calls', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
    addTearDown(dio.close);
    final captured = <RequestOptions>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured.add(options);
          handler.resolve(
            Response(
              requestOptions: options,
              data: {'data': {}},
              statusCode: 200,
            ),
          );
        },
      ),
    );
    final api = ApiGateway(dio);
    await api.request('me', token: 'private');
    await api.request('home');
    expect(captured.first.headers['Authorization'], 'Bearer private');
    expect(captured.last.headers.containsKey('Authorization'), isFalse);
    expect(captured.first.followRedirects, isFalse);
    await expectLater(
      api.request('https://evil.example/me', token: 'private'),
      throwsArgumentError,
    );
    expect(captured.length, 2);
  });
  test('429 backoff prevents further network traffic', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
    addTearDown(dio.close);
    var calls = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          calls++;
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.badResponse,
              response: Response(
                requestOptions: options,
                statusCode: 429,
                headers: Headers.fromMap({
                  'retry-after': ['60'],
                }),
              ),
            ),
          );
        },
      ),
    );
    final api = ApiGateway(dio);
    for (var i = 0; i < 2; i++) {
      await expectLater(
        api.request('home'),
        throwsA(
          isA<ApiFailure>().having(
            (e) => e.kind,
            'kind',
            FailureKind.rateLimited,
          ),
        ),
      );
    }
    expect(calls, 1);
  });
}
