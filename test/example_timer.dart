import 'package:hiitbox/data/timer_files.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// Een timer zoals OpenHIIT hem exporteert: 3 rondes van 6 oefeningen.
Map<String, dynamic> openHiitJson({List<String> activities = const []}) => {
      'id': 'timer',
      'name': 'WOD',
      'timerIndex': 2,
      'totalTime': 1810,
      'intervals': 0,
      'activeIntervals': 6,
      'activities': activities,
      'showMinutes': 1,
      'color': 4294198070,
      'timeSettings': {
        'id': 'times',
        'timerId': 'timer',
        'workTime': 60,
        'restTime': 15,
        'breakTime': 60,
        'warmupTime': 300,
        'cooldownTime': 60,
        'getReadyTime': 10,
        'restarts': 2,
      },
      'soundSettings': {
        'id': 'sounds',
        'timerId': 'timer',
        'workSound': 'short-whistle',
        'restSound': 'short-rest-beep',
        'halfwaySound': 'short-halfway-beep',
        'endSound': 'long-bell',
        'countdownSound': 'countdown-beep',
        'breakSound': 'horn',
      },
    };

/// Dezelfde timer, met een opwarming van vier oefeningen en een pauze erna.
WorkoutTimer exampleTimer({List<String> activities = const []}) {
  final timer = WorkoutTimer.fromJson(openHiitJson(activities: activities));
  return timer.copyWith(
    times: timer.times
        .copyWith(warmupExercises: 4, warmup: 60, pauseAfterWarmup: 60),
    warmupNames: ['Touwtjespringen', 'Armen zwaaien', 'Knieheffen', ''],
  );
}

/// De timer na bewaren en opnieuw openen.
WorkoutTimer reload(WorkoutTimer timer) =>
    decodeTimers(encodeTimers([timer])).single;
