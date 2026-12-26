import 'package:flutter/foundation.dart';
import 'package:hiitbox/models/sound_settings.dart';
import 'package:hiitbox/models/time_settings.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// De timer die je aan het bewerken bent, tot je hem bewaart.
class TimerDraft extends ChangeNotifier {
  WorkoutTimer _timer;
  bool _saved;

  TimerDraft(this._timer, {required bool saved}) : _saved = saved;

  WorkoutTimer get timer => _timer;

  /// Of alles bewaard is, en je dus kunt starten.
  bool get saved => _saved;

  void markSaved() {
    _saved = true;
    notifyListeners();
  }

  void change(WorkoutTimer timer) {
    _timer = timer;
    _saved = false;
    notifyListeners();
  }

  void changeTimes(TimeSettings times) => change(_timer.copyWith(times: times));

  void changeSound(SoundMoment moment, String sound) =>
      change(_timer.copyWith(sounds: _timer.sounds.change(moment, sound)));

  /// Wat er nog ontbreekt, of niets als je kunt bewaren.
  String? get problem {
    final times = _timer.times;
    if (_timer.name.trim().isEmpty) return 'Geef de timer een naam.';
    if (times.exercises == 0) return 'Vul het aantal oefeningen in.';
    if (times.work == 0) return 'Vul de tijd per oefening in.';
    return null;
  }
}
