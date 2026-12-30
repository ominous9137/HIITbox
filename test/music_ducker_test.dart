import 'package:background_hiit_timer/models/timer_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/models/sound_settings.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:hiitbox/workout/intervals.dart';
import 'package:hiitbox/workout/music_ducker.dart';

import 'example_timer.dart';

const _exercise = 6;

/// Op welke tienden van een seconde de muziek stiller staat.
List<double> _quiet(WorkoutTimer timer, int index, {bool paused = false}) {
  final intervals = buildIntervals(timer, buildSteps(timer));
  final tenths = intervals[index].time * 10;
  return [
    for (int left = tenths; left >= 0; left--)
      if (needsQuiet(
          TimerState(
              paused, '', index, left * 100000, tenths * 100000, 80, false),
          intervals))
        left / 10,
  ];
}

void main() {
  test('rond de piep halverwege en het aftellen', () {
    final quiet = _quiet(exampleTimer(), _exercise);
    expect(quiet.where((left) => left > 10), [
      for (int left = 307; left >= 300; left--) left / 10,
    ]);
    expect(quiet.where((left) => left <= 10).first, 4.3);
    expect(quiet.last, 0.1);
  });

  test('niet halverwege een pauze, en niet terwijl je stilstaat', () {
    expect(_quiet(exampleTimer(), 5).first, 4.3);
    expect(_quiet(exampleTimer(), _exercise, paused: true), isEmpty);
  });

  test('niet als er geen geluid klinkt', () {
    var sounds = const SoundSettings();
    for (final moment in SoundMoment.values) {
      sounds = sounds.change(moment, '');
    }
    final silent = exampleTimer().copyWith(sounds: sounds);
    expect(_quiet(silent, _exercise), isEmpty);
  });
}
