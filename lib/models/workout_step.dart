import 'package:flutter/material.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// De soorten stappen in een workout, met hun naam en kleur op het scherm.
enum StepKind {
  getReady('Maak je klaar', Colors.black),
  warmup('Opwarming', Colors.orange),
  exercise('Oefening', Colors.green),
  rest('Rust', Colors.red),
  pause('Pauze', Colors.teal),
  cooldown('Cooling-down', Colors.blue);

  const StepKind(this.label, this.color);

  final String label;
  final Color color;

  /// Tijdens deze stappen wacht je op wat erna komt.
  bool get isWaiting => this == getReady || this == rest || this == pause;
}

/// Eén stap van de workout, zoals een oefening of een pauze.
class WorkoutStep {
  final StepKind kind;
  final int seconds;

  /// De naam die je zelf invulde, of niets.
  final String name;

  /// De ronde, en de plaats in de ronde of in de opwarming. Tellen vanaf 0.
  final int round;
  final int index;

  /// Bijvoorbeeld "Ronde 2 · 3 van 6", of niets tijdens het wachten.
  final String progress;

  const WorkoutStep(
    this.kind,
    this.seconds, {
    this.name = '',
    this.round = 0,
    this.index = 0,
    this.progress = '',
  });

  String get title => name.isEmpty ? kind.label : name;
}

/// De volledige workout, stap voor stap. Stappen van nul seconden vallen weg.
List<WorkoutStep> buildSteps(WorkoutTimer timer) {
  final times = timer.times;
  return [
    WorkoutStep(StepKind.getReady, times.getReady),
    ..._warmup(timer),
    for (int round = 0; round < times.rounds; round++) ...[
      ..._round(timer, round),
      if (round < times.rounds - 1) _betweenRounds(timer, round),
    ],
    WorkoutStep(StepKind.cooldown, times.cooldown),
  ].where((step) => step.seconds > 0).toList();
}

/// De oefeningen van de opwarming volgen op elkaar; de pauze komt erna.
List<WorkoutStep> _warmup(WorkoutTimer timer) {
  final times = timer.times;
  final count = times.warmupExercises;
  if (times.warmup == 0) return const [];
  return [
    for (int i = 0; i < count; i++)
      WorkoutStep(
        StepKind.warmup,
        times.warmup,
        name: timer.warmupName(i),
        index: i,
        progress: count > 1 ? 'Opwarming · ${i + 1} van $count' : '',
      ),
    WorkoutStep(StepKind.pause, times.pauseAfterWarmup),
  ];
}

List<WorkoutStep> _round(WorkoutTimer timer, int round) {
  final times = timer.times;
  final prefix = times.rounds > 1 ? 'Ronde ${round + 1} · ' : '';
  return [
    for (int i = 0; i < times.exercises; i++) ...[
      if (i > 0) WorkoutStep(StepKind.rest, times.rest, round: round),
      WorkoutStep(
        StepKind.exercise,
        times.work,
        name: timer.exerciseName(round, i),
        round: round,
        index: i,
        progress: '$prefix${i + 1} van ${times.exercises}',
      ),
    ],
  ];
}

/// Zonder pauze tussen de rondes krijg je de gewone rust.
WorkoutStep _betweenRounds(WorkoutTimer timer, int round) {
  final pause = timer.times.pauseBetweenRounds;
  return pause > 0
      ? WorkoutStep(StepKind.pause, pause, round: round)
      : WorkoutStep(StepKind.rest, timer.times.rest, round: round);
}

int totalSeconds(WorkoutTimer timer) =>
    buildSteps(timer).fold(0, (sum, step) => sum + step.seconds);
