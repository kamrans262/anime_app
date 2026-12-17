import 'package:anime_app/shared/widgets/branding/brand_icon.dart';
import 'package:anime_app/shared/widgets/layout/adaptive_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('switches between bar and rail by constraints', (tester) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final width in [320.0, 840.0]) {
      await tester.binding.setSurfaceSize(Size(width, 480));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdaptiveNavigation(
              destinations: const [
                AppDestination('Home', BrandGlyph.home),
                AppDestination('Explore', BrandGlyph.explore),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
              child: const Center(child: Text('Content')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(NavigationRail),
        width >= 600 ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(NavigationBar),
        width < 600 ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
