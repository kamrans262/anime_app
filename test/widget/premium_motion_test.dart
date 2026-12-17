import 'package:anime_app/app/router/motion_navigation.dart';
import 'package:anime_app/shared/animations/app_press_effect.dart';
import 'package:anime_app/shared/animations/motion_entrance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('press feedback scales while preserving the tap action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
      child: AppPressEffect(enabled: true, child: TextButton(onPressed: () => taps++, child: const Text('Tap'))),
    ))));
    final gesture = await tester.startGesture(tester.getCenter(find.text('Tap')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 0.97);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
  });

  testWidgets('tab transition preserves state and hides inactive content', (tester) async {
    var index = 0;
    late StateSetter update;
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: StatefulBuilder(
      builder: (context, setState) {
        update = setState;
        return MotionBranchContainer(index: index, children: [
          TextField(controller: controller),
          const Center(child: Text('Second')),
        ]);
      },
    ))));
    await tester.enterText(find.byType(TextField), 'remember me');
    update(() => index = 1);
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    update(() => index = 0);
    await tester.pumpAndSettle();
    expect(find.text('remember me'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion skips press and entrance transitions', (tester) async {
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: child!),
      home: const Scaffold(body: MotionEntrance(child: AppPressEffect(enabled: true, child: Text('Content')))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Content'), findsOneWidget);
    expect(find.byType(AnimatedScale), findsNothing);
    expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
  });
}
