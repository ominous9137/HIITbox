import 'package:background_hiit_timer/background_timer.dart';
import 'package:background_hiit_timer/background_timer_controller.dart';
import 'package:background_hiit_timer/models/timer_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:hiitbox/workout/finished_view.dart';
import 'package:hiitbox/workout/intervals.dart';
import 'package:hiitbox/workout/music_ducker.dart';
import 'package:hiitbox/workout/phrases.dart';
import 'package:hiitbox/workout/workout_view.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Laat de workout lopen. De teller zelf draait in een dienst op de
/// achtergrond, zodat hij doorgaat als het scherm uit staat.
class WorkoutPage extends StatefulWidget {
  final WorkoutTimer timer;

  const WorkoutPage(this.timer, {super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final _controller = CountdownController(autoStart: true);
  late final _steps = buildSteps(widget.timer);
  late final _intervals = buildIntervals(widget.timer, _steps);
  late final MusicDucker _ducker;
  bool _paused = false;

  /// Eén keer gekozen per workout, zodat ze niet elke seconde veranderen.
  String _motivation = pickPhrase(motivations);
  String _praise = pickPhrase(praises);

  @override
  void initState() {
    super.initState();
    _ducker = MusicDucker(_intervals);
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _ducker.dispose();
    super.dispose();
  }

  /// Tijdens een pauze mag het scherm gewoon uitgaan.
  void _setPaused(bool paused) {
    setState(() => _paused = paused);
    paused ? _controller.pause() : _controller.resume();
    WakelockPlus.toggle(enable: !paused);
  }

  void _restart() {
    if (_paused) _setPaused(false);
    setState(() {
      _motivation = pickPhrase(motivations);
      _praise = pickPhrase(praises);
    });
    _controller.restart();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Countdown(
          controller: _controller,
          intervals: _intervals,
          build: (_, state) => _isFinished(state)
              ? FinishedView(timerName: widget.timer.name, onRestart: _restart)
              : _buildRunning(state),
        ),
      ),
    );
  }

  /// De plaats telt mee, want een oefening kan ook "End" heten.
  bool _isFinished(TimerState state) =>
      state.status == 'End' &&
      state.currentMicroSeconds <= 0 &&
      state.currentInterval == _steps.length - 1;

  Widget _buildRunning(TimerState state) => WorkoutView(
        steps: _steps,
        current: state.currentInterval,
        secondsLeft:
            (state.currentMicroSeconds / Duration.microsecondsPerSecond)
                .round(),
        showMinutes: widget.timer.showMinutes,
        paused: _paused,
        motivation: _motivation,
        praise: _praise,
        onPause: () => _setPaused(!_paused),
        onNext: _controller.skipNext,
        onPrevious: _controller.skipPrevious,
        onRestart: _restart,
      );
}
