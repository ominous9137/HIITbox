import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/app.dart';
import 'package:hiitbox/data/timer_list.dart';
import 'package:hiitbox/data/timer_store.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:hiitbox/settings/theme_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'example_timer.dart';

/// Bewaart in het geheugen in plaats van in een bestand.
class _MemoryStore implements TimerStore {
  List<WorkoutTimer> timers;

  _MemoryStore(this.timers);

  @override
  Future<List<WorkoutTimer>> load() async => timers;

  @override
  Future<void> save(List<WorkoutTimer> timers) async => this.timers = timers;
}

Finder _field(String key) => find.descendant(
    of: find.byKey(Key(key)), matching: find.byType(EditableText));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<_MemoryStore> open(WidgetTester tester,
      [List<WorkoutTimer> timers = const [],
      Size size = const Size(412, 2600)]) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = _MemoryStore(timers);
    await tester.pumpWidget(
        HiitboxApp(theme: ThemeSettings(), timers: TimerList(store)));
    await tester.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('een nieuwe timer maken en bewaren', (tester) async {
    final store = await open(tester);
    expect(find.text('Nog geen timers'), findsOneWidget);
    await tap(tester, find.byKey(const Key('new-timer')));

    // Zonder naam kun je niet bewaren.
    await tap(tester, find.text('Bewaren'));
    expect(find.text('Geef de timer een naam.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('name')), 'Mijn workout');
    await tester.enterText(_field('exercises'), '6');
    await tester.enterText(_field('rounds'), '3');
    await tester.enterText(_field('work').first, '1');
    await tester.enterText(_field('work').last, '30');
    await tester.enterText(_field('warmup-exercises'), '4');
    await tester.enterText(_field('warmup').first, '1');
    await tester.pump();
    await tester.enterText(_field('warmup-pause').first, '1');
    await tap(tester, find.text('Bewaren'));

    final times = store.timers.single.times;
    expect(store.timers.single.name, 'Mijn workout');
    expect((times.rounds, times.exercises, times.work), (3, 6, 90));
    expect((times.warmupExercises, times.warmup, times.pauseAfterWarmup),
        (4, 60, 60));
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('oefeningen een naam geven in de opwarming en per ronde',
      (tester) async {
    final store = await open(tester, [exampleTimer()], const Size(412, 4000));
    await tap(tester, find.text('WOD'));
    await tap(tester, find.byKey(const Key('exercises-tab')));

    expect(find.text('Ronde 3 van 3'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('warmup-0-3')), 'Rekken');
    await tester.enterText(find.byKey(const Key('exercise-1-0')), 'Squats');
    await tap(tester, find.text('Bewaren'));

    final timer = store.timers.single;
    expect(timer.warmupName(3), 'Rekken');
    expect(timer.exerciseName(0, 0), '');
    expect(timer.exerciseName(1, 0), 'Squats');

    await tap(tester, find.byKey(const Key('copy-round-1')));
    expect(find.text('Squats'), findsNWidgets(3));
  });

  testWidgets('een naam blijft staan als hij uit beeld schuift',
      (tester) async {
    await open(tester, [exampleTimer()], const Size(412, 700));
    await tap(tester, find.text('WOD'));
    await tap(tester, find.byKey(const Key('exercises-tab')));

    final field = find.byKey(const Key('warmup-0-3'));
    await tester.enterText(field, 'Rekken');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.fling(find.byType(ListView), const Offset(0, -2000), 4000);
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    await tester.fling(find.byType(ListView), const Offset(0, 4000), 8000);
    await tester.pumpAndSettle();
    expect(find.text('Rekken'), findsOneWidget);
  });

  testWidgets('verwijderen kun je ongedaan maken', (tester) async {
    final other = exampleTimer().copyWith(id: 'other', name: 'Tweede');
    final store = await open(tester, [exampleTimer(), other]);

    await tester.drag(find.text('WOD'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(store.timers.single.name, 'Tweede');

    await tap(tester, find.text('Ongedaan maken'));
    expect(store.timers.map((timer) => timer.name), ['WOD', 'Tweede']);
  });

  for (final size in const [Size(412, 915), Size(915, 412)]) {
    testWidgets('alle schermen passen op $size', (tester) async {
      await open(tester, [exampleTimer()], size);
      await tap(tester, find.byKey(const Key('settings')));
      expect(find.text('Accentkleur'), findsOneWidget);
      await tap(tester, find.byTooltip('Terug'));

      await tap(tester, find.text('WOD'));
      await tap(tester, find.byKey(const Key('sounds-tab')));
      expect(find.text('Toeter'), findsOneWidget);
      await tap(tester, find.byKey(const Key('exercises-tab')));
      expect(find.text('Knieheffen'), findsOneWidget);
    });
  }
}
