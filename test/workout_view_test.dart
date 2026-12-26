import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/workout/workout_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'example_timer.dart';

const _names = ['Pompen', 'Zijwaarts planking', 'Squats', 'Dips', 'E', 'F'];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final steps = buildSteps(exampleTimer(activities: _names));

  Future<void> show(WidgetTester tester, Size size, int current) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutView(
          steps: steps,
          current: current,
          secondsLeft: 42,
          showMinutes: true,
          paused: false,
          onPause: () {},
          onNext: () {},
          onPrevious: () {},
          onRestart: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Text name(WidgetTester tester) => tester.widget(find.descendant(
      of: find.byKey(const Key('step-name')), matching: find.byType(Text)));

  for (final size in const [Size(412, 915), Size(915, 412)]) {
    testWidgets('de opwarming toont haar eigen oefening op $size',
        (tester) async {
      await show(tester, size, 1);
      expect(name(tester).data, 'TOUWTJESPRINGEN');
      expect(find.text('Opwarming · 1 van 4'), findsOneWidget);
    });

    testWidgets('de pauze na de opwarming toont de eerste oefening op $size',
        (tester) async {
      await show(tester, size, 5);
      expect(name(tester).data, 'POMPEN');
      expect(find.text('Pauze · straks:'), findsOneWidget);
    });

    testWidgets('de volgende oefening is groter dan de huidige op $size',
        (tester) async {
      await show(tester, size, 7);
      expect(name(tester).data, 'ZIJWAARTS PLANKING');
      final waiting = name(tester).style!.fontSize!;
      await show(tester, size, 8);
      expect(name(tester).data, 'ZIJWAARTS PLANKING');
      expect(waiting, greaterThan(name(tester).style!.fontSize!));
    });

    testWidgets('elke stap past op $size', (tester) async {
      for (int i = 0; i < steps.length; i++) {
        await show(tester, size, i);
      }
      expect(name(tester).data, 'COOLING-DOWN');
    });
  }
}
