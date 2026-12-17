import 'package:anime_app/app/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('custom scheme accepts only app routes without credentials', () {
    expect(
      AppRoutes.platformDestination(Uri.parse('donghua4all://app/anime/42')),
      '/anime/42',
    );
    for (final uri in [
      'https://app/anime/42',
      'donghua4all://other/anime/42',
      'donghua4all://app/anime/42?token=secret',
      'donghua4all://app/diagnostics',
    ]) {
      expect(AppRoutes.platformDestination(Uri.parse(uri)), AppRoutes.home);
    }
  });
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
