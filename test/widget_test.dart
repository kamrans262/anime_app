import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/features/diagnostics/presentation/foundation_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:anime_app/features/diagnostics/application/health_provider.dart';
import 'package:anime_app/features/diagnostics/data/api_health_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Shows verified API status', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiHealthProvider.overrideWith(
            (ref) async => const ApiHealth(name: 'Donghua4All', version: 'v1'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const FoundationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Connected to Donghua4All API v1'), findsOneWidget);
    expect(find.text('Check connection'), findsOneWidget);
  });

  testWidgets('Shows a safe retry state after API failure', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          apiHealthProvider.overrideWith(
            (ref) async => throw const FormatException('Invalid response'),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const FoundationScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Unable to connect'), findsOneWidget);
    expect(find.text('Check connection'), findsOneWidget);
  });
}
