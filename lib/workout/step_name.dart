import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:hiitbox/models/workout_step.dart';

/// De naam van de oefening. Terwijl je wacht staat de volgende er al, zo
/// groot als past. Tijdens de oefening zelf is de naam kleiner.
class StepName extends StatelessWidget {
  final WorkoutStep step;

  /// Wat er na het wachten komt, of niets tijdens een oefening.
  final WorkoutStep? next;

  const StepName({super.key, required this.step, required this.next});

  @override
  Widget build(BuildContext context) {
    final next = this.next;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (next != null)
            Text(
              '${step.kind.label} · straks:',
              textScaler: TextScaler.noScaling,
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
          Flexible(
            child: AutoSizeText(
              (next ?? step).title.toUpperCase(),
              key: const Key('step-name'),
              maxLines: next == null ? 1 : 2,
              minFontSize: 16,
              wrapWords: false,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: next == null ? 36 : 120,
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
