import 'package:flutter/foundation.dart';
import 'package:hiitbox/data/timer_store.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// De timers op het startscherm. Elke wijziging wordt meteen bewaard.
class TimerList extends ChangeNotifier {
  final TimerStore _store;
  List<WorkoutTimer> _timers = const [];

  TimerList(this._store);

  List<WorkoutTimer> get timers => _timers;

  Future<void> load() async {
    _timers = await _store.load();
    notifyListeners();
  }

  /// Een nieuwe timer komt bovenaan, een bestaande blijft op zijn plaats.
  Future<void> put(WorkoutTimer timer) => _change([
        if (!contains(timer.id)) timer,
        for (final other in _timers) other.id == timer.id ? timer : other,
      ]);

  Future<void> addAll(List<WorkoutTimer> timers) =>
      _change([..._timers, ...timers]);

  Future<void> insert(int index, WorkoutTimer timer) =>
      _change([..._timers]..insert(index.clamp(0, _timers.length), timer));

  Future<void> remove(String id) =>
      _change(_timers.where((timer) => timer.id != id).toList());

  /// [to] is de plaats in de lijst zonder de timer die je versleept.
  Future<void> move(int from, int to) {
    final timers = [..._timers];
    timers.insert(to, timers.removeAt(from));
    return _change(timers);
  }

  bool contains(String id) => _timers.any((timer) => timer.id == id);

  Future<void> _change(List<WorkoutTimer> timers) {
    _timers = timers;
    notifyListeners();
    return _store.save(timers);
  }
}
