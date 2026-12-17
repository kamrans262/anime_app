import 'package:anime_app/core/theme/app_colors.dart';
import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/shared/widgets/buttons/app_button.dart';
import 'package:anime_app/shared/widgets/indicators/app_badge.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shared controls visual baseline', (tester) async {
    for (final name in ['Outfit', 'Inter']) {
      final loader = FontLoader(name)
        ..addFont(rootBundle.load('assets/fonts/$name.ttf'));
      await loader.load();
    }
    const key = ValueKey('shared-controls');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: AppColors.background,
                child: SizedBox(
                  width: 280,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppButton(
                          label: 'Watch now',
                          fullWidth: true,
                          onPressed: () {},
                        ),
                        const SizedBox(height: 12),
                        AppButton(
                          label: 'View details',
                          fullWidth: true,
                          variant: AppButtonVariant.outlined,
                          onPressed: () {},
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            AppBadge('Ongoing', accent: true),
                            SizedBox(width: 8),
                            AppBadge('HD'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('goldens/shared_controls.png'),
    );
  });
}
