import 'package:anime_app/core/theme/app_theme.dart';
import 'package:anime_app/shared/widgets/buttons/app_button.dart';
import 'package:anime_app/shared/widgets/buttons/app_icon_button.dart';
import 'package:anime_app/shared/widgets/states/app_skeleton.dart';
import 'package:anime_app/shared/widgets/states/app_skeleton_pulse.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('controls have labels and minimum targets with large text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    addTearDown(semantics.dispose);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: Column(
            children: [
              AppButton(label: 'Watch now', fullWidth: true, onPressed: () {}),
              AppIconButton(
                icon: const Icon(Icons.search),
                tooltip: 'Search',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets('reduced motion stops skeleton pulse', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 100,
              child: AppSkeletonPulse(child: AppSkeleton()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Opacity>(
            find.descendant(
              of: find.byType(AppSkeletonPulse),
              matching: find.byType(Opacity),
            ),
          )
          .opacity,
      1,
    );
  });
}
