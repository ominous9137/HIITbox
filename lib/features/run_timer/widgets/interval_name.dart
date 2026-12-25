import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:openhiit/features/run_timer/widgets/models/timer_list_model_animated.dart';
import 'package:openhiit/features/run_timer/widgets/models/timer_list_tile_model.dart';

/// Shows which exercise it is about, e.g. "PUSH-UPS".
///
/// While counting down to an exercise, during a rest for example, this is what
/// comes next, as large as the available space allows. During the exercise
/// itself its name is smaller, which leaves the room to the countdown.
///
class IntervalName extends StatelessWidget {
  final TimerListModelAnimated<TimerListTileModel> intervalTiles;

  const IntervalName({super.key, required this.intervalTiles});

  /// Whether the current interval counts down to another one.
  static bool showsNext(TimerListModelAnimated<TimerListTileModel> tiles) =>
      tiles.length > 1 && tiles[0].interval == 0;

  @override
  Widget build(BuildContext context) {
    if (intervalTiles.length == 0) return const SizedBox();

    final next = showsNext(intervalTiles);
    final name = intervalTiles[next ? 1 : 0].action;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (next)
            Text(
              '${intervalTiles[0].action} · next:',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          Flexible(
            child: AutoSizeText(
              name.toUpperCase(),
              key: const Key('interval-name'),
              maxLines: next ? 2 : 1,
              minFontSize: 16,
              wrapWords: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: next ? 120 : 36,
                fontWeight: FontWeight.bold,
                height: 1.05,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
