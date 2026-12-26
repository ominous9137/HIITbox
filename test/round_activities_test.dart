import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openhiit/core/models/timer_type.dart';
import 'package:openhiit/core/providers/timer_creation_provider/timer_creation_provider.dart';
import 'package:openhiit/core/utils/interval_calculation.dart';
import 'package:openhiit/features/edit_timer/ui/widgets/tabs/editor_tab/editor_tab.dart';
import 'package:provider/provider.dart';

TimerType _timer({List<String> activities = const []}) => TimerType.fromJson({
      'id': 'timer',
      'name': 'WOD',
      'activeIntervals': 2,
      'activities': activities,
      'timeSettings': {
        'workTime': 60,
        'restTime': 15,
        'breakTime': 60,
        'warmupTime': 300,
        'cooldownTime': 60,
        'getReadyTime': 10,
        'restarts': 2,
      },
      'soundSettings': <String, dynamic>{},
    });

List<String> _exercises(TimerType timer) => generateIntervalsFromTimer(timer)
    .where((i) => i.time == 60 && !['Break', 'Cooldown'].contains(i.name))
    .map((i) => i.name)
    .toList();

void main() {
  test('names of one round, as in OpenHIIT, are used in every round', () {
    expect(_exercises(_timer(activities: ['A', 'B'])),
        ['A', 'B', 'A', 'B', 'A', 'B']);
  });

  test('renaming one round leaves the others alone', () {
    final provider = TimerCreationProvider()
      ..setTimer(_timer(activities: ['A', 'B']))
      ..setActivity(1, 0, 'C');

    expect(_exercises(provider.timer), ['A', 'B', 'C', 'B', 'A', 'B']);

    // The names survive the export and import, and the database.
    expect(_exercises(TimerType.fromJson(provider.timer.toJson())),
        ['A', 'B', 'C', 'B', 'A', 'B']);
    expect(TimerType.fromMap(provider.timer.toMap()).activities,
        ['A', 'B', 'C', 'B', 'A', 'B']);
  });

  test('names stay in their round when the number of exercises changes', () {
    final provider = TimerCreationProvider()
      ..setTimer(_timer(activities: ['A', 'B', 'C', 'D', 'E', 'F']))
      ..setActiveIntervals(0)
      ..setActiveIntervals(3);

    expect(_exercises(provider.timer),
        ['A', 'B', 'Work', 'C', 'D', 'Work', 'E', 'F', 'Work']);
  });

  test('names come back when the number of rounds is retyped', () {
    final provider = TimerCreationProvider()
      ..setTimer(_timer(activities: ['A', 'B', 'C', 'D', 'E', 'F']))
      ..setTimerTimeSettingPart(restarts: 0);
    expect(_exercises(provider.timer), ['A', 'B']);

    provider.setTimerTimeSettingPart(restarts: 3);
    expect(
        _exercises(provider.timer), ['A', 'B', 'C', 'D', 'E', 'F', 'A', 'B']);
  });

  test('a timer without names stays without names', () {
    final provider = TimerCreationProvider()
      ..setTimer(_timer())
      ..setActiveIntervals(4);
    expect(provider.timer.activities, isEmpty);
  });

  group('Exercises tab', () {
    Future<TimerCreationProvider> pump(
        WidgetTester tester, TimerType timer) async {
      tester.view.physicalSize = const Size(412, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final provider = TimerCreationProvider()..setTimer(timer);
      await tester.pumpWidget(ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: EditorTab(
                onEdited: (_) {}, scrollController: ScrollController()),
          ),
        ),
      ));
      return provider;
    }

    testWidgets('shows a field per exercise in each round', (tester) async {
      final provider = await pump(tester, _timer(activities: ['A', 'B']));

      expect(find.text('Round 1 of 3'), findsOneWidget);
      expect(find.text('Round 3 of 3'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(6));

      await tester.enterText(find.byKey(const Key('activity-3')), 'Squats');
      expect(_exercises(provider.timer), ['A', 'B', 'A', 'Squats', 'A', 'B']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('copies a round after asking to replace names', (tester) async {
      final provider = await pump(
          tester, _timer(activities: ['A', 'B', 'C', 'D', 'E', 'F']));

      await tester.tap(find.byKey(const Key('copy-round-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(_exercises(provider.timer), ['A', 'B', 'C', 'D', 'E', 'F']);

      await tester.tap(find.byKey(const Key('copy-round-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(_exercises(provider.timer), ['C', 'D', 'C', 'D', 'C', 'D']);
      expect(find.text('C'), findsNWidgets(3));
    });

    testWidgets('keeps a name that scrolled out of view', (tester) async {
      await pump(tester, _timer());
      tester.view.physicalSize = const Size(412, 300);
      await tester.pump();

      final field = find.byKey(const Key('activity-0'));
      await tester.scrollUntilVisible(field, 50,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(field, 'Squats');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      final list = tester.widget<ListView>(find.byType(ListView)).controller!;
      final offset = list.offset;
      list.jumpTo(list.position.maxScrollExtent);
      await tester.pump();
      expect(field, findsNothing);
      list.jumpTo(offset);
      await tester.pump();

      expect(find.descendant(of: field, matching: find.text('Squats')),
          findsOneWidget);
    });

    testWidgets('an exercise can be called Rest', (tester) async {
      await pump(tester, _timer(activities: ['Rest', 'B']));
      expect(find.byType(TextFormField), findsNWidgets(6));
    });
  });
}
