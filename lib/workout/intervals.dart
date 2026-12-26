import 'package:background_hiit_timer/models/interval_type.dart';
import 'package:hiitbox/models/sound_settings.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// Vertaalt de stappen naar wat de teller op de achtergrond nodig heeft: hoe
/// lang ze duren, en welk geluid er wanneer klinkt.
List<IntervalType> buildIntervals(WorkoutTimer timer, List<WorkoutStep> steps) {
  final sounds = timer.sounds;
  return [
    for (final (index, step) in steps.indexed)
      IntervalType(
        id: '${timer.id}-$index',
        workoutId: timer.id,
        time: step.seconds,
        name: step.title,
        color: timer.color,
        intervalIndex: index,
        startSound: switch (step.kind) {
          StepKind.getReady => '',
          StepKind.warmup || StepKind.exercise => sounds[SoundMoment.work],
          StepKind.rest || StepKind.cooldown => sounds[SoundMoment.rest],
          StepKind.pause => sounds[SoundMoment.pause],
        },
        halfwaySound:
            step.kind == StepKind.exercise ? sounds[SoundMoment.halfway] : '',
        countdownSound: sounds[SoundMoment.countdown],
        endSound: index == steps.length - 1 ? sounds[SoundMoment.end] : '',
      ),
  ];
}
