import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/models/sound_settings.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:hiitbox/workout/intervals.dart';

import 'example_timer.dart';

const _six = ['A', 'B', 'C', 'D', 'E', 'F'];

List<String> _exercises(WorkoutTimer timer) => [
      for (final step in buildSteps(timer))
        if (step.kind == StepKind.exercise) step.name,
    ];

void main() {
  group('de stappen', () {
    test('van een timer uit OpenHIIT', () {
      final timer = WorkoutTimer.fromJson(openHiitJson());
      final kinds = buildSteps(timer).map((step) => step.kind).toList();

      expect(kinds.take(4), [
        StepKind.getReady,
        StepKind.warmup,
        StepKind.exercise,
        StepKind.rest,
      ]);
      expect(kinds.where((kind) => kind == StepKind.exercise), hasLength(18));
      expect(kinds.where((kind) => kind == StepKind.pause), hasLength(2));
      expect(kinds.last, StepKind.cooldown);
      expect(totalSeconds(timer), 1795);
    });

    test('van een opwarming met vier oefeningen en een pauze', () {
      final steps = buildSteps(exampleTimer(activities: _six));

      expect(steps.take(7).map((step) => step.title), [
        'Maak je klaar',
        'Touwtjespringen',
        'Armen zwaaien',
        'Knieheffen',
        'Opwarming',
        'Pauze',
        'A',
      ]);
      expect(steps[2].progress, 'Opwarming · 2 van 4');
      expect(steps[6].progress, 'Ronde 1 · 1 van 6');
      // Vier minuten en één minuut pauze duren even lang als vijf minuten.
      expect(totalSeconds(exampleTimer()), 1795);
    });

    test('hebben rust tussen de rondes als er geen pauze is', () {
      final timer = exampleTimer();
      final steps = buildSteps(
          timer.copyWith(times: timer.times.copyWith(pauseBetweenRounds: 0)));
      expect(steps.where((step) => step.kind == StepKind.rest), hasLength(17));
    });
  });

  group('de namen', () {
    test('van OpenHIIT gelden in elke ronde', () {
      final timer = WorkoutTimer.fromJson(openHiitJson(activities: _six));
      expect(_exercises(timer), [..._six, ..._six, ..._six]);
    });

    test('"Work" betekent geen naam', () {
      final timer =
          WorkoutTimer.fromJson(openHiitJson(activities: ['Work', 'B']));
      expect(timer.exerciseName(0, 0), '');
      expect(buildSteps(timer)[2].title, 'Oefening');
    });

    test('per ronde blijven bewaard', () {
      final timer = exampleTimer(activities: _six).nameExercise(1, 0, ' X ');
      expect(
          _exercises(reload(timer)), [..._six, 'X', ..._six.skip(1), ..._six]);
      expect(reload(timer).warmupName(2), 'Knieheffen');
      expect(reload(timer).times.pauseAfterWarmup, 60);
    });

    test('blijven bij hun ronde als je een aantal opnieuw intikt', () {
      final timer = exampleTimer(activities: _six).nameExercise(2, 5, 'X');
      final retyped = timer
          .withRounds(1)
          .copyWith(times: timer.times.copyWith(exercises: 0))
          .withRounds(3);
      expect(
          _exercises(
              retyped.copyWith(times: retyped.times.copyWith(exercises: 6))),
          _exercises(timer));
    });

    test('van een nieuwe ronde zijn die van de eerste', () {
      final timer = exampleTimer(activities: _six).withRounds(4);
      expect(_exercises(timer).skip(18), _six);
    });

    test('van één ronde gaan naar alle rondes', () {
      final timer = exampleTimer(activities: _six).nameExercise(1, 0, 'X');
      expect(timer.copyRoundReplacesNames(1), isTrue);
      final copied = timer.copyRound(1);
      expect(copied.copyRoundReplacesNames(1), isFalse);
      expect(_exercises(copied).where((name) => name == 'X'), hasLength(3));
    });
  });

  test('elke stap heeft zijn geluid', () {
    final timer = exampleTimer();
    final steps = buildSteps(timer);
    final intervals = buildIntervals(timer, steps);

    expect(intervals.take(7).map((interval) => interval.startSound), [
      '',
      ...List.filled(4, 'short-whistle'),
      'horn',
      'short-whistle',
    ]);
    expect(intervals[6].halfwaySound, 'short-halfway-beep');
    expect(intervals[1].halfwaySound, '');
    expect(intervals.last.endSound, 'long-bell');
    expect(intervals.map((interval) => interval.id).toSet(),
        hasLength(steps.length));
  });

  test('geen geluid blijft geen geluid', () {
    final sounds = const SoundSettings().change(SoundMoment.pause, '');
    expect(SoundSettings.fromJson(sounds.toJson())[SoundMoment.pause], '');
    expect(SoundSettings.fromJson({'restSound': 'none'})[SoundMoment.rest], '');
  });
}
