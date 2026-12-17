import 'package:anime_app/core/responsive/app_breakpoints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('navigation switches based on available width', () {
    expect(AppBreakpoints.useRail(599), isFalse);
    expect(AppBreakpoints.useRail(600), isTrue);
  });
  test('grid uses bounded responsive columns', () {
    expect(AppBreakpoints.columns(100), 1);
    expect(AppBreakpoints.columns(320), 2);
    expect(AppBreakpoints.columns(800), 5);
    expect(AppBreakpoints.columns(4000), 7);
  });
}
