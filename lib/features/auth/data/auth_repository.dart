import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_gateway.dart';
import '../../../core/network/json_contract.dart';
import '../domain/member.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiGatewayProvider)),
);

final class AuthRepository {
  const AuthRepository(this._api);
  final ApiGateway _api;

  Future<MemberSession> login({
    required String email,
    required String password,
    required String deviceName,
  }) async => MemberSession.fromJson(
    envelope(
      await _api.request(
        'auth/login',
        method: 'POST',
        body: {
          'email': email.trim(),
          'password': password,
          'device_name': deviceName,
        },
      ),
    ),
  );

  Future<MemberSession> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
    required String deviceName,
  }) async => MemberSession.fromJson(
    envelope(
      await _api.request(
        'auth/register',
        method: 'POST',
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'password_confirmation': confirmation,
          'device_name': deviceName,
        },
      ),
    ),
  );

  Future<Member> me(String token) async =>
      Member.fromJson(envelope(await _api.request('me', token: token)));
  Future<Member> updateName(String token, String name) async => Member.fromJson(
    envelope(
      await _api.request(
        'me',
        method: 'PATCH',
        token: token,
        body: {'name': name.trim()},
      ),
    ),
  );
  Future<void> logout(String token) async {
    await _api.request('auth/logout', method: 'POST', token: token);
  }

  Future<void> forgotPassword(String email) async {
    await _api.request(
      'auth/forgot-password',
      method: 'POST',
      body: {'email': email.trim()},
    );
  }

  Future<void> resendVerification(String token) async {
    await _api.request(
      'auth/resend-verification',
      method: 'POST',
      token: token,
    );
  }

  Future<void> changePassword(
    String token,
    String current,
    String password,
    String confirmation,
  ) async {
    await _api.request(
      'auth/password',
      method: 'PUT',
      token: token,
      body: {
        'current_password': current,
        'password': password,
        'password_confirmation': confirmation,
      },
    );
  }
}
