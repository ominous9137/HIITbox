import 'package:flutter/material.dart';
import 'package:openhiit/core/models/timer_type.dart';
import 'package:uuid/uuid.dart';

class TimerCreationProvider extends ChangeNotifier {
  TimerType _timer = TimerType.empty();

  TimerType get timer => _timer;

  /// Exercise names per round. This can hold more rounds and exercises than the
  /// timer has, so that names survive while the user retypes those numbers.
  List<List<String>> _activities = [];

  void _loadActivities() {
    _activities = _timer.activities.isEmpty
        ? []
        : [
            for (int round = 0; round < _timer.rounds; round++)
              [
                for (int i = 0; i < _timer.activeIntervals; i++)
                  _timer.activityName(round, i)
              ]
          ];
  }

  /// Fits [_activities] to the rounds and exercises of the timer. A new round
  /// starts with the names of the first one.
  void _syncActivities() {
    if (_activities.isEmpty) {
      _timer = _timer.copyWith({'activities': <String>[]});
      return;
    }
    while (_activities.length < _timer.rounds) {
      _activities.add([..._activities.first]);
    }
    for (final round in _activities) {
      while (round.length < _timer.activeIntervals) {
        round.add(TimerType.defaultActivity);
      }
    }
    _timer = _timer.copyWith({
      'activities': [
        for (final round in _activities.take(_timer.rounds))
          ...round.take(_timer.activeIntervals)
      ],
    });
  }

  /// Names exercise [index] in [round], both starting at 0.
  ///
  /// This doesn't notify, as it runs on each key press in the name's own field.
  void setActivity(int round, int index, String name) {
    if (_activities.isEmpty) _activities = [[]];
    _syncActivities();
    _activities[round][index] =
        name.trim().isEmpty ? TimerType.defaultActivity : name.trim();
    _syncActivities();
    _isEdited = true;
  }

  /// Whether [copyRoundToAll] would replace a name that the user entered.
  bool copyRoundOverwrites(int round) {
    for (int r = 0; r < _timer.rounds; r++) {
      for (int i = 0; i < _timer.activeIntervals; i++) {
        final name = _timer.activityName(r, i);
        if (name != TimerType.defaultActivity &&
            name != _timer.activityName(round, i)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Gives every round the exercise names of [round].
  void copyRoundToAll(int round) {
    if (_activities.isEmpty) return;
    _syncActivities();
    final names = _activities[round];
    _activities = [
      for (int r = 0; r < _timer.rounds; r++) [...names]
    ];
    _syncActivities();
    _isEdited = true;
    notifyListeners();
  }

  bool _isEdited = false;
  bool get isEdited => _isEdited;

  bool get breakEnabled => _timer.timeSettings.restarts > 0;

  void markEdited() {
    if (!_isEdited) {
      _isEdited = true;
      notifyListeners();
    }
  }

  void clear() {
    final timerId = Uuid().v4();
    _timer = TimerType.empty()..id = timerId;
    _timer.timeSettings.id = Uuid().v4();
    _timer.timeSettings.timerId = timerId;
    _timer.soundSettings.id = Uuid().v4();
    _timer.soundSettings.timerId = timerId;
    _activities = [];
    _isEdited = false;
    notifyListeners();
  }

  void setTimer(TimerType timer, {bool notify = true}) {
    _timer = timer.copy(); // or TimerType.fromJson(timer.toJson());
    _loadActivities();

    _isEdited = false;

    if (notify) {
      notifyListeners();
    }
  }

  void setTimerName(String name) {
    _timer = _timer.copyWith({
      'name': name,
    });
    _isEdited = true;
    notifyListeners();
  }

  void setTimerColor(int color) {
    _timer = _timer.copyWith({
      'color': color,
    });
    _isEdited = true;
    notifyListeners();
  }

  void setTimerShowMinutes(int showMinutes) {
    _timer = _timer.copyWith({
      'showMinutes': showMinutes,
    });
    _isEdited = true;
    notifyListeners();
  }

  void setActiveIntervals(int intervals) {
    _timer = _timer.copyWith({
      'activeIntervals': intervals,
    });
    _syncActivities();
    _isEdited = true;
    notifyListeners();
  }

  void setTotalTime(int totalTime) {
    _timer = _timer.copyWith({
      'totalTime': totalTime,
    });
    // This happens on save, so no need to mark as edited.
    notifyListeners();
  }

  void setTimerTimeSettingPart({
    int? workTime,
    int? restTime,
    int? breakTime,
    int? warmupTime,
    int? cooldownTime,
    int? getReadyTime,
    int? restarts,
  }) {
    _timer.timeSettings = _timer.timeSettings.copyWith({}, updates: {
      if (workTime != null) 'workTime': workTime,
      if (restTime != null) 'restTime': restTime,
      if (breakTime != null) 'breakTime': breakTime,
      if (warmupTime != null) 'warmupTime': warmupTime,
      if (cooldownTime != null) 'cooldownTime': cooldownTime,
      if (getReadyTime != null) 'getReadyTime': getReadyTime,
      if (restarts != null) 'restarts': restarts,
    });
    _timer = _timer.copyWith({
      'timeSettings': _timer.timeSettings,
    });
    if (restarts != null) _syncActivities();
    _isEdited = true;
    notifyListeners();
  }

  void setTimerSoundSettingPart({
    String? workSound,
    String? restSound,
    String? halfwaySound,
    String? endSound,
    String? countdownSound,
    String? breakSound,
  }) {
    _timer.soundSettings = _timer.soundSettings.copyWith({}, updates: {
      if (workSound != null) 'workSound': workSound,
      if (restSound != null) 'restSound': restSound,
      if (halfwaySound != null) 'halfwaySound': halfwaySound,
      if (endSound != null) 'endSound': endSound,
      if (countdownSound != null) 'countdownSound': countdownSound,
      if (breakSound != null) 'breakSound': breakSound,
    });
    _timer = _timer.copyWith({
      'soundSettings': _timer.soundSettings,
    });
    _isEdited = true;
    notifyListeners();
  }
}
