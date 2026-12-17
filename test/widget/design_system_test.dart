import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/dev/design_system/showcase_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in const [
    Size(320, 640),
    Size(390, 844),
    Size(840, 1000),
    Size(844, 390),
  ]) {
    testWidgets('showcase is responsive at $size', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const DesignSystemShowcase()),
      );
      // The loading-button preview deliberately animates indefinitely.
      await tester.pump(const Duration(milliseconds: 650));
      expect(find.text('Design system'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Poster skeletons'));
      // The loading-button preview deliberately animates indefinitely.
      await tester.pump(const Duration(milliseconds: 650));
      expect(find.text('Poster skeletons'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
