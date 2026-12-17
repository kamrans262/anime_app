import 'dart:async';

import 'package:anime_app/core/network/api_gateway.dart';
import 'package:anime_app/features/auth/application/auth_controller.dart';
import 'package:anime_app/features/auth/data/session_storage.dart';
import 'package:anime_app/features/auth/domain/member.dart';
import 'package:anime_app/features/library/application/library_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MemorySessionStorage implements SessionStorage {
  @override
  Future<SavedCredential?> read() async => null;
  @override
  Future<void> save(MemberSession session) async {}
  @override
  Future<void> clear() async {}
}

void main() {
  test('account switch never reuses the previous account library', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://example.com/api/v1/'));
    addTearDown(dio.close);
    var loginCount = 0;
    final second = Completer<void>();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) async {
          if (request.path == 'auth/login') {
            loginCount++;
            final token = (loginCount == 1 ? 'a' : 'b') * 64;
            handler.resolve(
              Response(
                requestOptions: request,
                data: {
                  'data': {
                    'token': token,
                    'token_type': 'Bearer',
                    'expires_at': '2099-01-01T00:00:00Z',
                    'user': {
                      'id': loginCount,
                      'name': 'Member',
                      'email': 'fixture@example.com',
                      'email_verified': true,
                    },
                  },
                },
              ),
            );
          } else if (request.path == 'bookmarks') {
            final isFirst =
                request.headers['Authorization'] == 'Bearer ${'a' * 64}';
            if (!isFirst) await second.future;
            handler.resolve(
              Response(
                requestOptions: request,
                data: {
                  'data': [
                    {
                      'id': isFirst ? 11 : 22,
                      'slug': 'fixture',
                      'title': 'Fixture',
                      'status': 'ongoing',
                    },
                  ],
                  'current_page': 1,
                  'last_page': 1,
                  'total': 1,
                },
              ),
            );
          } else {
            handler.resolve(Response(requestOptions: request, statusCode: 204));
          }
        },
      ),
    );
    final container = ProviderContainer(
      overrides: [
        sessionStorageProvider.overrideWithValue(MemorySessionStorage()),
        apiGatewayProvider.overrideWithValue(ApiGateway(dio)),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(bookmarksProvider, (_, _) {});
    addTearDown(subscription.close);
    await container.read(authProvider.future);
    await container
        .read(authProvider.notifier)
        .login(email: 'first@example.com', password: 'test');
    for (
      var i = 0;
      i < 30 && container.read(bookmarksProvider)?.asData == null;
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(
      container.read(bookmarksProvider)?.asData?.value.items.single.id,
      11,
    );
    await container.read(authProvider.notifier).logout();
    expect(container.read(bookmarksProvider), isNull);
    await container
        .read(authProvider.notifier)
        .login(email: 'second@example.com', password: 'test');
    expect(container.read(bookmarksProvider)?.asData, isNull);
    second.complete();
    for (
      var i = 0;
      i < 30 && container.read(bookmarksProvider)?.asData == null;
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(
      container.read(bookmarksProvider)?.asData?.value.items.single.id,
      22,
    );
  });
}
