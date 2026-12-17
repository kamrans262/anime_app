import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Optional client configuration: no Firebase initialization on ordinary launches.
abstract final class FirebasePushClient {
  static const enabled = bool.fromEnvironment('ENABLE_PUSH');
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<FirebaseMessaging> messaging() async {
    if (!enabled || !supported) throw StateError('Push is not configured.');
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    return FirebaseMessaging.instance;
  }

  static Future<bool> requestPermission() async {
    final client = await messaging();
    final settings = await client.requestPermission();
    return granted(settings);
  }

  static bool granted(NotificationSettings settings) =>
      settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional;

  /// Never log a token. Logout must still succeed if Firebase is unreachable.
  static Future<void> disable() async {
    if (!enabled || !supported || Firebase.apps.isEmpty) return;
    try {
      final client = FirebaseMessaging.instance;
      await client
          .setAutoInitEnabled(false)
          .timeout(const Duration(seconds: 3));
      await client.deleteToken().timeout(const Duration(seconds: 3));
    } catch (_) {
      // Server-side session revocation is the other delivery safeguard.
    }
  }
}
