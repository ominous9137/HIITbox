import 'package:flutter_test/flutter_test.dart';
import 'package:openhiit/core/models/timer_type.dart';
import 'package:openhiit/core/utils/interval_calculation.dart';

TimerType _timer({int restarts = 0, List<String> activities = const []}) =>
    TimerType.fromJson({
      'id': 'timer',
      'name': 'WOD',
      'activeIntervals': 6,
      'activities': activities,
      'timeSettings': {
        'workTime': 60,
        'restTime': 15,
        'breakTime': 60,
        'warmupTime': 300,
        'cooldownTime': 60,
        'getReadyTime': 10,
        'restarts': restarts,
      },
      'soundSettings': <String, dynamic>{},
    });

int _total(TimerType timer) =>
    generateIntervalsFromTimer(timer).fold(0, (sum, i) => sum + i.time);

void main() {
  test('the first exercise follows the warmup without a rest', () {
    final names =
        generateIntervalsFromTimer(_timer()).map((i) => i.name).toList();

    expect(names.take(4), ['Get Ready', 'Warmup', 'Work', 'Rest']);
    expect(names.where((n) => n == 'Rest'), hasLength(5));
    expect(names.last, 'Cooldown');
  });

  test('the total time has no extra rest', () {
    expect(_total(_timer()), 805);
    expect(_total(_timer(restarts: 1)), 1300);
    expect(_total(_timer(restarts: 2)), 1795);
  });

  test('exercise names come back in every round', () {
    final names = generateIntervalsFromTimer(
            _timer(restarts: 1, activities: ['Pompen', 'Squats']))
        .map((i) => i.name)
        .toList();

    expect(names.where((n) => n == 'Pompen'), hasLength(2));
    expect(names.where((n) => n == 'Squats'), hasLength(2));
    expect(names.where((n) => n == 'Work'), hasLength(8));
  });
}
