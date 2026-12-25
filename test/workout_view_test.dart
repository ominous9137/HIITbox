import 'package:background_hiit_timer/background_timer_controller.dart';
import 'package:background_hiit_timer/models/timer_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openhiit/features/run_timer/widgets/landscape_timer_view.dart';
import 'package:openhiit/features/run_timer/widgets/models/timer_list_model_animated.dart';
import 'package:openhiit/features/run_timer/widgets/models/timer_list_tile_model.dart';
import 'package:openhiit/features/run_timer/widgets/portrait_timer_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

TimerListTileModel tile(String action, int interval, int seconds) =>
    TimerListTileModel(
        action: action,
        showMinutes: 1,
        interval: interval,
        total: 6,
        seconds: seconds);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(
      WidgetTester tester, Size size, List<TimerListTileModel> items) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final listKey = GlobalKey<AnimatedListState>();
    final tiles = TimerListModelAnimated<TimerListTileModel>(
      listKey: listKey,
      initialItems: items,
      removedItemBuilder: (_, __, ___) => const SizedBox(),
    );
    final state = TimerState.empty()..currentMicroSeconds = 42000000;
    final controller = CountdownController();

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.green,
        body: size.width > size.height
            ? LandscapeWorkoutView(
                timerState: state,
                controller: controller,
                paused: false,
                volume: .8,
                togglePause: () {},
                changeVolume: false,
                toggleVolumeSlider: () {},
                listKey: listKey,
                intervalTiles: tiles,
                showMinutes: 1)
            : PortraitWorkoutView(
                timerState: state,
                controller: controller,
                paused: false,
                volume: .8,
                togglePause: () {},
                changeVolume: false,
                toggleVolumeSlider: () {},
                listKey: listKey,
                intervalTiles: tiles,
                showMinutes: 1),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final (label, size) in [
    ('portrait', const Size(412, 915)),
    ('landscape', const Size(915, 412)),
  ]) {
    for (final name in ['Pompen', 'Zijwaarts planking']) {
      double fontSize(WidgetTester tester) => tester
          .widget<Text>(find.descendant(
              of: find.byKey(const Key('interval-name')),
              matching: find.byType(Text)))
          .style!
          .fontSize!;

      testWidgets(
          '$label: "$name" is large before the exercise and smaller '
          'during it', (tester) async {
        await pump(tester, size,
            [tile('Rest', 0, 15), tile(name, 3, 60), tile('Rest', 0, 15)]);
        expect(find.text(name.toUpperCase()), findsOneWidget);
        expect(find.text('Rest · next:'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final before = fontSize(tester);

        await tester.pumpWidget(const SizedBox());
        await pump(tester, size, [tile(name, 3, 60), tile('Rest', 0, 15)]);
        expect(find.text(name.toUpperCase()), findsOneWidget);
        expect(find.textContaining('next:'), findsNothing);
        expect(tester.takeException(), isNull);
        expect(before, greaterThan(fontSize(tester)));
      });
    }
  }

  testWidgets('the cooldown shows its own name', (tester) async {
    await pump(tester, const Size(412, 915), [tile('Cooldown', 0, 60)]);
    expect(find.text('COOLDOWN'), findsOneWidget);
  });
}
