import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/shared/widgets/indicators/app_progress_bar.dart';
import 'package:anime_app/shared/widgets/inputs/app_filter_chip.dart';
import 'package:anime_app/shared/widgets/inputs/app_search_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('search clear emits an empty query', (tester) async {
    final controller = TextEditingController(text: 'Donghua');
    addTearDown(controller.dispose);
    String? value;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: AppSearchBar(
            controller: controller,
            onChanged: (query) => value = query,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(value, '');
  });

  testWidgets('filter and progress use shared controls', (tester) async {
    bool? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Column(
            children: [
              AppFilterChip(
                label: 'Fantasy',
                selected: false,
                onSelected: (value) => selected = value,
              ),
              const AppProgressBar(progress: 2),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Fantasy'));
    expect(selected, isTrue);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      1,
    );
  });
}
