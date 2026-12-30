import 'package:flutter/material.dart';
import 'package:hiitbox/format.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/workout/control_bar.dart';
import 'package:hiitbox/workout/screen_scale.dart';
import 'package:hiitbox/workout/step_list.dart';
import 'package:hiitbox/workout/step_text.dart';
import 'package:hiitbox/workout/step_text_view.dart';

/// Het scherm tijdens de workout: de naam, de teller, de knoppen en de lijst.
class WorkoutView extends StatelessWidget {
  final List<WorkoutStep> steps;
  final int current;
  final int secondsLeft;
  final bool showMinutes;
  final bool paused;

  /// De spreuk bij het klaarmaken en die bij de cooling-down.
  final String motivation;
  final String praise;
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
    required this.motivation,
    required this.praise,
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

  /// Tijdens een oefening krijgt de teller de meeste plaats, anders de tekst.
  /// De verdeling hangt af van de vorm van het scherm.
  Widget _buildMain({required bool landscape}) {
    final content = StepText.of(steps, current, secondsLeft,
        motivation: motivation, praise: praise);
    final (text, clock) = switch ((content.room, landscape)) {
      (TextRoom.large, false) => (24, 21),
      (TextRoom.medium, false) => (15, 30),
      (TextRoom.small, false) => (9, 36),
      (TextRoom.large, true) => (42, 26),
      (TextRoom.medium, true) => (30, 38),
      (TextRoom.small, true) => (18, 50),
    };
    return Column(
      children: [
        Expanded(flex: landscape ? 16 : 8, child: _Header(_step.progress)),
        Expanded(
            flex: text, child: StepTextView(content, key: ValueKey(current))),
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
                style: TextStyle(
                    color: Colors.white, fontSize: 26 * screenScale(context))),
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
