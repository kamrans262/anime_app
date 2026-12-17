import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/application/auth_controller.dart';
import 'api_failure.dart';
import 'api_gateway.dart';
import 'json_contract.dart';

/// Scoped to the currently verified account. No private response is persisted.
final memberGatewayProvider = Provider.autoDispose
    .family<MemberGateway, Object>((ref, scope) {
      final current = ref.watch(memberScopeProvider);
      final session = ref.read(authProvider).asData?.value;
      if (session == null || current != scope || session.expired) {
        throw const ApiFailure(FailureKind.unauthorized, 'Sign in first.');
      }
      final cancellation = CancelToken();
      ref.onDispose(cancellation.cancel);
      return MemberGateway(
        ref.watch(apiGatewayProvider),
        session.token,
        cancellation,
        () async {
          if (ref.mounted) {
            await ref
                .read(authProvider.notifier)
                .expireIfCurrent(session.token);
          }
        },
      );
    });

final class MemberGateway {
  const MemberGateway(this._api, this._token, this._cancel, this._expire);
  final ApiGateway _api;
  final String _token;
  final CancelToken _cancel;
  final Future<void> Function() _expire;
  Future<Object?> request(
    String path, {
    String method = 'GET',
    Json? body,
    Json? query,
  }) async {
    try {
      return await _api.request(
        path,
        method: method,
        body: body,
        query: query,
        token: _token,
        cancelToken: _cancel,
      );
    } on ApiFailure catch (e) {
      if (e.kind == FailureKind.unauthorized) await _expire();
      rethrow;
    }
  }
}
