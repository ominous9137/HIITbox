import 'package:background_hiit_timer/models/interval_type.dart';
import 'package:openhiit/core/models/interval_display_model.dart';
import 'package:openhiit/core/models/timer_type.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

List<IntervalType> generateIntervalsFromTimer(TimerType timer) {
  List<IntervalType> intervals = [];
  int idx = 0;

  void addInterval({
    required String id,
    required String name,
    required int time,
    required String startSound,
    String countdownSound = "",
    String halfwaySound = "",
    String endSound = "",
  }) {
    if (time > 0) {
      intervals.add(IntervalType(
        id: id,
        workoutId: timer.id,
        time: time,
        name: name,
        color: timer.color,
        intervalIndex: idx++,
        startSound: startSound,
        countdownSound: countdownSound,
        halfwaySound: halfwaySound,
        endSound: endSound,
      ));
    }
  }

  addInterval(
    id: Uuid().v4(),
    name: "Get Ready",
    time: timer.timeSettings.getReadyTime,
    startSound: "",
    countdownSound: timer.soundSettings.countdownSound,
  );

  addInterval(
    id: Uuid().v4(),
    name: "Warmup",
    time: timer.timeSettings.warmupTime,
    startSound: timer.soundSettings.workSound,
    countdownSound: timer.soundSettings.countdownSound,
  );

  for (int iteration = 0; iteration < timer.rounds; iteration++) {
    for (int i = 0; i < timer.activeIntervals; i++) {
      addInterval(
        id: Uuid().v4(),
        name: timer.activityName(iteration, i),
        time: timer.timeSettings.workTime,
        startSound: timer.soundSettings.workSound,
        countdownSound: timer.soundSettings.countdownSound,
        halfwaySound: timer.soundSettings.halfwaySound,
      );

      if (i < timer.activeIntervals - 1) {
        addInterval(
          id: Uuid().v4(),
          name: "Rest",
          time: timer.timeSettings.restTime,
          startSound: timer.soundSettings.restSound,
          countdownSound: timer.soundSettings.countdownSound,
        );
      }
    }

    if (iteration < timer.timeSettings.restarts) {
      addInterval(
        id: Uuid().v4(),
        name: timer.timeSettings.breakTime > 0 ? "Break" : "Rest",
        time: timer.timeSettings.breakTime > 0
            ? timer.timeSettings.breakTime
            : timer.timeSettings.restTime,
        startSound: timer.timeSettings.breakTime > 0
            ? timer.soundSettings.breakSound
            : timer.soundSettings.restSound,
        countdownSound: timer.soundSettings.countdownSound,
      );
    }
  }

  addInterval(
    id: Uuid().v4(),
    name: "Cooldown",
    time: timer.timeSettings.cooldownTime,
    startSound: timer.soundSettings.restSound,
    countdownSound: timer.soundSettings.countdownSound,
  );

  if (intervals.isNotEmpty) {
    intervals.last.endSound = timer.soundSettings.endSound;
  }

  return intervals;
}

/// The full workout for display, with the round and exercise that each interval
/// belongs to. This doesn't look at the names, because an exercise can be
/// called "Rest" too.
///
List<IntervalDisplayModel> generateIntervalDisplaysForTimer(TimerType timer) {
  final settings = timer.timeSettings;
  final displays = <IntervalDisplayModel>[];

  void add(String name, int seconds, {int? round, int activeIndex = 0}) {
    if (seconds <= 0) return;
    displays.add(IntervalDisplayModel(
      index: displays.length,
      round: round,
      activeIndex: activeIndex,
      name: name,
      seconds: seconds,
      showMinutes: timer.showMinutes == 1,
    ));
  }

  add('Get Ready', settings.getReadyTime);
  add('Warmup', settings.warmupTime);
  for (int round = 0; round < timer.rounds; round++) {
    for (int i = 0; i < timer.activeIntervals; i++) {
      add(timer.activityName(round, i), settings.workTime,
          round: round, activeIndex: i + 1);
      if (i < timer.activeIntervals - 1) {
        add('Rest', settings.restTime, round: round);
      }
    }
    if (round < timer.rounds - 1) {
      settings.breakTime > 0
          ? add('Break', settings.breakTime, round: round)
          : add('Rest', settings.restTime, round: round);
    }
  }
  add('Cooldown', settings.cooldownTime);

  return displays;
}

Color getIntervalColor(String name) {
  switch (name.toLowerCase()) {
    case 'rest':
      return Colors.red;
    case 'get ready':
      return Colors.black;
    case 'warmup':
      return Colors.orange;
    case 'cooldown':
      return Colors.blue;
    case 'break':
      return Colors.teal;
    default:
      return Colors.green; // fallback color
  }
}
