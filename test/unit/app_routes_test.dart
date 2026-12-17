import 'package:anime_app/app/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only known internal destinations can be restored', () {
    expect(AppRoutes.safeDestination('/anime/42'), '/anime/42');
    expect(AppRoutes.safeDestination('/notifications'), '/notifications');
    for (final value in [
      'https://evil.example',
      '//evil.example',
      '/anime/-1',
      '/anime/abc',
      '/sign-in',
      '/startup',
      '/home?next=evil',
    ]) {
      expect(AppRoutes.safeDestination(value), AppRoutes.home);
    }
    expect(
      Uri.parse(AppRoutes.loginFor('/notifications')).queryParameters['next'],
      '/notifications',
    );
  });
}
