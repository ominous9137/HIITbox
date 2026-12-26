import 'package:flutter/material.dart';
import 'package:hiitbox/format.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/workout/control_bar.dart';
import 'package:hiitbox/workout/step_list.dart';
import 'package:hiitbox/workout/step_name.dart';

/// Het scherm tijdens de workout: de naam, de teller, de knoppen en de lijst.
class WorkoutView extends StatelessWidget {
  final List<WorkoutStep> steps;
  final int current;
  final int secondsLeft;
  final bool showMinutes;
  final bool paused;
  final VoidCallback onPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onRestart;

  const WorkoutView({
    super.key,
    required this.steps,
    required this.current,
    required this.secondsLeft,
    required this.showMinutes,
    required this.paused,
    required this.onPause,
    required this.onNext,
    required this.onPrevious,
    required this.onRestart,
  });

  WorkoutStep get _step => steps[current];

  @override
  Widget build(BuildContext context) {
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final main = _buildMain(landscape: landscape);
    final list =
        StepList(steps: steps, current: current, showMinutes: showMinutes);
    return ColoredBox(
      color: _step.kind.color,
      child: SafeArea(
        child: Flex(
          direction: landscape ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(flex: landscape ? 43 : 63, child: main),
            Expanded(flex: landscape ? 57 : 37, child: list),
          ],
        ),
      ),
    );
  }

  /// Tijdens het wachten krijgt de naam de meeste plaats, tijdens een
  /// oefening de teller. De verdeling hangt af van de vorm van het scherm.
  Widget _buildMain({required bool landscape}) {
    final next = _step.kind.isWaiting && current + 1 < steps.length
        ? steps[current + 1]
        : null;
    final (name, clock) = switch ((landscape, next != null)) {
      (false, true) => (24, 21),
      (false, false) => (9, 36),
      (true, true) => (42, 26),
      (true, false) => (18, 50),
    };
    return Column(
      children: [
        Expanded(flex: landscape ? 16 : 8, child: _Header(_step.progress)),
        Expanded(flex: name, child: StepName(step: _step, next: next)),
        Expanded(flex: clock, child: _Clock(_clockText)),
        Expanded(
          flex: landscape ? 20 : 10,
          child: ControlBar(
            paused: paused,
            onPause: onPause,
            onNext: onNext,
            onPrevious: onPrevious,
            onRestart: onRestart,
          ),
        ),
      ],
    );
  }

  String get _clockText => formatClock(secondsLeft, showMinutes: showMinutes);
}

/// De terugknop en hoe ver je zit.
class _Header extends StatelessWidget {
  final String progress;

  const _Header(this.progress);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          key: const Key('leave'),
          tooltip: 'Stoppen',
          color: Colors.white,
          iconSize: 32,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(progress,
                style: const TextStyle(color: Colors.white, fontSize: 26)),
          ),
        ),
        // Even breed als de knop, zodat de tekst in het midden staat.
        const SizedBox(width: 48),
      ],
    );
  }
}

/// De teller, zo groot als past.
class _Clock extends StatelessWidget {
  final String text;

  const _Clock(this.text);

  @override
  Widget build(BuildContext context) => FittedBox(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            text,
            key: const Key('clock'),
            textScaler: TextScaler.noScaling,
            style: const TextStyle(
              fontFamily: 'DM Mono',
              fontSize: 200,
              height: 1,
              color: Colors.white,
            ),
          ),
        ),
      );
}
