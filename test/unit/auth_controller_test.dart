import 'package:anime_app/core/network/api_gateway.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/auth/data/session_storage.dart';
import 'package:anime_app/features/auth/domain/member.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TestStorage implements SessionStorage {
  SavedCredential? saved;
  @override
  Future<SavedCredential?> read() async => saved;
  @override
  Future<void> save(MemberSession session) async {
    saved = SavedCredential(session.token, session.expiresAt);
  }

  @override
  Future<void> clear() async {
    saved = null;
  }
}

void main() {
  test(
    'login stores secure credential abstraction; logout clears state',
    () async {
      final storage = TestStorage();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
      addTearDown(dio.close);
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: request.path == 'auth/login'
                    ? {
                        'data': {
                          'token': 'a' * 64,
                          'token_type': 'Bearer',
                          'expires_at': '2099-01-01T00:00:00Z',
                          'user': {
                            'id': 7,
                            'name': 'Fixture',
                            'email': 'test@example.com',
                            'email_verified': false,
                          },
                        },
                      }
                    : null,
              ),
            );
          },
        ),
      );
      final container = ProviderContainer(
        overrides: [
          sessionStorageProvider.overrideWithValue(storage),
          apiGatewayProvider.overrideWithValue(ApiGateway(dio)),
        ],
      );
      addTearDown(container.dispose);
      expect(await container.read(authProvider.future), isNull);
      await container
          .read(authProvider.notifier)
          .login(email: 'test@example.com', password: 'fixture-password');
      expect(container.read(currentMemberProvider)?.id, 7);
      expect(storage.saved?.token, 'a' * 64);
      await container.read(authProvider.notifier).logout();
      expect(container.read(currentMemberProvider), isNull);
      expect(storage.saved, isNull);
    },
  );
  test('expired server session clears stored credentials', () async {
    final storage = TestStorage()
      ..saved = SavedCredential('a' * 64, DateTime.utc(2099));
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          handler.reject(
            DioException(
              requestOptions: request,
              type: DioExceptionType.badResponse,
              response: Response(requestOptions: request, statusCode: 401),
            ),
          );
        },
      ),
    );
    final container = ProviderContainer(
      overrides: [
        sessionStorageProvider.overrideWithValue(storage),
        apiGatewayProvider.overrideWithValue(ApiGateway(dio)),
      ],
    );
    addTearDown(container.dispose);
    expect(await container.read(authProvider.future), isNull);
    expect(storage.saved, isNull);
  });
}
