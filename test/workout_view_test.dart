import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/workout/finished_view.dart';
import 'package:hiitbox/workout/workout_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'example_timer.dart';

const _names = ['Pompen', 'Zijwaarts planking', 'Squats', 'Dips', 'E', 'F'];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final steps = buildSteps(exampleTimer(activities: _names));

  Future<void> show(WidgetTester tester, Size size, int current,
      {int secondsLeft = 42}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: WorkoutView(
          steps: steps,
          current: current,
          secondsLeft: secondsLeft,
          showMinutes: true,
          paused: false,
          motivation: 'Wake up and work out!',
          praise: 'Superpower! Goed gedaan!',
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

  Text shown(WidgetTester tester) => tester.widget(find.descendant(
      of: find.byKey(const Key('step-text')), matching: find.byType(Text)));

  double fontSize(WidgetTester tester) => shown(tester).style!.fontSize!;

  for (final size in const [
    Size(412, 915),
    Size(915, 412),
    Size(1280, 800),
    Size(800, 1280),
  ]) {
    group('op $size', () {
      testWidgets('toont het klaarmaken eerst een spreuk', (tester) async {
        await show(tester, size, 0, secondsLeft: 4);
        expect(shown(tester).data, 'Wake up and work out!');
        expect(find.text('Maak je klaar · straks:'), findsNothing);

        await show(tester, size, 0, secondsLeft: 3);
        expect(shown(tester).data, 'TOUWTJESPRINGEN');
        expect(find.text('Maak je klaar · straks:'), findsOneWidget);
      });

      testWidgets('kondigt de opwarming de volgende oefening aan',
          (tester) async {
        await show(tester, size, 1, secondsLeft: 4);
        expect(shown(tester).data, 'TOUWTJESPRINGEN');
        expect(find.text('Opwarming · 1 van 4'), findsOneWidget);

        await show(tester, size, 1, secondsLeft: 3);
        expect(shown(tester).data, 'ARMEN ZWAAIEN');
      });

      testWidgets('toont een pauze pas op het einde groot wat volgt',
          (tester) async {
        // Na de opwarming, en tussen twee rondes.
        for (final pause in [5, 17]) {
          await show(tester, size, pause, secondsLeft: 6);
          expect(shown(tester).data, 'PAUZE');
          final below = find.text('Straks: POMPEN');
          expect(tester.widget<Text>(below).style!.fontSize,
              lessThan(fontSize(tester) / 2));

          await show(tester, size, pause, secondsLeft: 5);
          expect(shown(tester).data, 'POMPEN');
          expect(find.text('Pauze · straks:'), findsOneWidget);
        }
      });

      testWidgets('toont een rust de hele tijd wat volgt', (tester) async {
        await show(tester, size, 7, secondsLeft: 15);
        expect(shown(tester).data, 'ZIJWAARTS PLANKING');
      });

      testWidgets('is de volgende oefening groter dan de huidige',
          (tester) async {
        await show(tester, size, 7, secondsLeft: 15);
        expect(shown(tester).data, 'ZIJWAARTS PLANKING');
        final waiting = fontSize(tester);
        // Ook op het einde blijft de oefening zelf in beeld.
        await show(tester, size, 8, secondsLeft: 2);
        expect(shown(tester).data, 'ZIJWAARTS PLANKING');
        expect(waiting, greaterThan(fontSize(tester)));
      });

      testWidgets('past elke stap', (tester) async {
        for (int i = 0; i < steps.length; i++) {
          await show(tester, size, i);
          await show(tester, size, i, secondsLeft: 1);
        }
        expect(shown(tester).data, 'Superpower! Goed gedaan!');
      });

      testWidgets('vult het slotscherm het hele scherm', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: FinishedView(timerName: 'WOD', onRestart: () {}),
          ),
        ));
        expect(tester.getSize(find.byType(FinishedView)), size);
        final title = tester.getRect(find.text('Goed gedaan!'));
        expect(title.center.dx, moreOrLessEquals(size.width / 2, epsilon: 1));
        // Stopt de confetti, anders loopt de test niet af.
        await tester.pumpWidget(const SizedBox());
      });
    });
  }
}
