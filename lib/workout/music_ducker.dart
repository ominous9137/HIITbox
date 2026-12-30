import 'dart:async';

import 'package:background_hiit_timer/models/interval_type.dart';
import 'package:background_hiit_timer/models/timer_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

/// Zet muziek van andere apps even stiller rond de signalen.
///
/// Luistert zelf naar de teller, want met het scherm uit tekent de app niets
/// meer maar klinken de signalen nog wel.
class MusicDucker {
  static const _channel = MethodChannel('hiitbox/music');

  /// Zo klinkt het laatste signaal nog uit voor de muziek terugkomt.
  static const _releaseDelay = Duration(milliseconds: 1200);

  final List<IntervalType> _intervals;
  late final StreamSubscription<Map<String, dynamic>?> _updates;
  Timer? _release;
  bool _quiet = false;

  MusicDucker(this._intervals) {
    _updates = FlutterBackgroundService().on('update').listen((update) {
      if (update != null) _follow(TimerState.fromMap(update));
    });
  }

  void _follow(TimerState state) {
    if (needsQuiet(state, _intervals)) {
      _release?.cancel();
      _release = null;
      _setQuiet(true);
    } else if (_quiet) {
      _release ??= Timer(_releaseDelay, () => _setQuiet(false));
    }
  }

  void _setQuiet(bool quiet) {
    if (_quiet == quiet) return;
    _quiet = quiet;
    _channel.invokeMethod<void>(quiet ? 'duck' : 'release');
  }

  void dispose() {
    _updates.cancel();
    _release?.cancel();
    _setQuiet(false);
  }
}

/// Of er zo meteen een signaal klinkt. We beginnen iets vroeger, omdat muziek
/// niet in één klap stiller wordt.
bool needsQuiet(TimerState state, List<IntervalType> intervals) {
  final left = state.currentMicroSeconds / Duration.microsecondsPerSecond;
  if (state.paused || left <= 0) return false;

  final interval = intervals[state.currentInterval];
  final next = state.currentInterval + 1 < intervals.length
      ? intervals[state.currentInterval + 1].startSound
      : interval.endSound;
  // De eerste aftelpiep klinkt op 3,5 seconden, het volgende signaal op 0,7.
  if (interval.countdownSound.isNotEmpty && left <= 4.3) return true;
  if (next.isNotEmpty && left <= 1.5) return true;

  final sinceHalfway = interval.time / 2 - left;
  return interval.halfwaySound.isNotEmpty &&
      sinceHalfway > -0.8 &&
      sinceHalfway <= 0;
}
