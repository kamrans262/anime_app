import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/member_gateway.dart';
import '../../../core/network/json_contract.dart';
import '../domain/notification_models.dart';

final notificationRepositoryProvider = Provider.autoDispose
    .family<NotificationRepository, Object>(
      (ref, scope) =>
          NotificationRepository(ref.watch(memberGatewayProvider(scope))),
    );

final class NotificationRepository {
  const NotificationRepository(this._api);
  final MemberGateway _api;
  Future<NotificationInbox> inbox({int page = 1}) async =>
      NotificationInbox.fromJson(
        await _api.request(
          'notifications',
          query: {'page': page, 'per_page': 20},
        ),
      );
  Future<void> read(int id) async {
    await _api.request('notifications/$id/read', method: 'PATCH');
  }

  Future<void> readAll() async {
    await _api.request('notifications/read-all', method: 'POST');
  }

  Future<NotificationPreferences> preferences() async =>
      NotificationPreferences.fromJson(
        envelope(await _api.request('notification-preferences')),
      );
  Future<NotificationPreferences> updatePreferences(
    NotificationPreferences preferences,
  ) async => NotificationPreferences.fromJson(
    envelope(
      await _api.request(
        'notification-preferences',
        method: 'PUT',
        body: preferences.toJson(),
      ),
    ),
  );
  Future<bool> registerDevice(String token, String platform) async => boolean(
    envelope(
      await _api.request(
        'devices',
        method: 'PUT',
        body: {'registration_token': token, 'platform': platform},
      ),
    )['push_configured'],
  );
  Future<void> removeDevice() async {
    await _api.request('devices', method: 'DELETE');
  }
}
