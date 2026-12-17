import 'package:anime_app/core/theme/app_colors.dart';
import 'package:anime_app/shared/widgets/branding/brand_icon.dart';
import 'package:anime_app/shared/widgets/layout/adaptive_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'large text selection keeps icon and label visible',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(const Size(320, 640));
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => AdaptiveNavigation(
                destinations: const [
                  AppDestination('Home', BrandGlyph.home),
                  AppDestination('Explore', BrandGlyph.explore),
                  AppDestination('Schedule', BrandGlyph.schedule),
                  AppDestination('Library', BrandGlyph.library),
                  AppDestination('Profile', BrandGlyph.profile),
                ],
                selectedIndex: selected,
                onSelected: (index) => setState(() => selected = index),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      void verify(String key, String label, bool active) {
        final tile = find.byKey(ValueKey('bottom-tab-$key'));
        final decoration =
            tester.widget<AnimatedContainer>(tile).decoration! as BoxDecoration;
        expect(
          decoration.color,
          active ? AppColors.navigationIndicator : Colors.transparent,
        );
        expect(decoration.shape, BoxShape.rectangle);
        final text = find.descendant(of: tile, matching: find.text(label));
        final icon = find.descendant(
          of: tile,
          matching: find.byType(BrandIcon),
        );
        final color = active
            ? AppColors.navigationSelected
            : AppColors.navigationInactive;
        expect(tester.widget<Text>(text).style?.color, color);
        expect(tester.widget<BrandIcon>(icon).color, color);
        expect(tester.getRect(tile).contains(tester.getCenter(text)), isTrue);
        expect(tester.getRect(tile).contains(tester.getCenter(icon)), isTrue);
        expect(tester.getSize(tile).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(tile).height, greaterThanOrEqualTo(48));
      }

      expect(
        tester
            .widget<Material>(
              find.byKey(const ValueKey('floating-bottom-navigation')),
            )
            .color,
        AppColors.navigationSurface,
      );
      verify('home', 'Home', true);
      verify('schedule', 'Schedule', false);
      await tester.tap(find.text('Schedule'));
      await tester.pumpAndSettle();
      expect(selected, 2);
      verify('home', 'Home', false);
      verify('schedule', 'Schedule', true);
      expect(tester.takeException(), isNull);
    },
  );

  for (final width in [320.0, 390.0, 540.0]) {
    testWidgets('selected tab is a true circle at width $width', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(Size(width, 800));
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => AdaptiveNavigation(
                destinations: const [
                  AppDestination('Home', BrandGlyph.home),
                  AppDestination('Explore', BrandGlyph.explore),
                  AppDestination('Latest', BrandGlyph.latest),
                  AppDestination('Saved', BrandGlyph.library),
                  AppDestination('Profile', BrandGlyph.profile),
                ],
                selectedIndex: selected,
                onSelected: (index) => setState(() => selected = index),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      void verify(String glyph, String label, bool active) {
        final tile = find.byKey(ValueKey('bottom-tab-$glyph'));
        final decoration =
            tester.widget<AnimatedContainer>(tile).decoration! as BoxDecoration;
        final size = tester.getSize(tile);
        expect(decoration.shape, BoxShape.circle);
        expect(size.width, size.height);
        expect(size.width, greaterThanOrEqualTo(48));
        expect(decoration.color, Colors.transparent);
        if (active) {
          final indicator = find.byKey(const ValueKey('sliding-navigation-indicator'));
          expect(tester.getCenter(indicator).dx, closeTo(tester.getCenter(tile).dx, 0.01));
          expect(tester.getCenter(indicator).dy, closeTo(tester.getCenter(tile).dy, 0.01));
          expect(tester.getSize(indicator), size);
        }
        final center = tester.getCenter(tile);
        final text = find.descendant(of: tile, matching: find.text(label));
        final icon = find.descendant(of: tile, matching: find.byType(BrandIcon));
        expect((tester.getCenter(text) - center).distance, lessThan(size.width / 2));
        expect((tester.getCenter(icon) - center).distance, lessThan(size.width / 2));
      }
      verify('home', 'Home', true);
      final indicator = find.byKey(const ValueKey('sliding-navigation-indicator'));
      final before = tester.getCenter(indicator).dx;
      await tester.tap(find.text('Explore'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.getCenter(indicator).dx, greaterThan(before));
      expect(tester.getCenter(indicator).dx, lessThan(tester.getCenter(find.byKey(const ValueKey('bottom-tab-explore'))).dx));
      await tester.pumpAndSettle();
      expect(selected, 1);
      verify('home', 'Home', false);
      verify('explore', 'Explore', true);
      expect(tester.takeException(), isNull);
    });
  }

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
        find.byType(FloatingBottomNavigation),
        width < 600 ? findsOneWidget : findsNothing,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
