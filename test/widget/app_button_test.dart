import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/shared/widgets/buttons/app_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('button invokes action and prevents loading submissions', (
    tester,
  ) async {
    var taps = 0;
    Future<void> render(bool loading) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Center(
            child: AppButton(
              label: 'Watch now',
              isLoading: loading,
              onPressed: () => taps++,
            ),
          ),
        ),
      ),
    );
    await render(false);
    await tester.tap(find.text('Watch now'));
    expect(taps, 1);
    await render(true);
    await tester.tap(find.text('Watch now'));
    expect(taps, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
