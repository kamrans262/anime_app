import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/dev/design_system/showcase_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in const [Size(320, 640), Size(390, 844), Size(840, 1000), Size(844, 390)]) {
    testWidgets('showcase is responsive at $size', (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: const DesignSystemShowcase(),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Design system'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('Poster skeletons'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Poster skeletons'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
