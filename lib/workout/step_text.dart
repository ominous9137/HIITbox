import 'package:hiitbox/models/workout_step.dart';

/// Hoeveel plaats de tekst krijgt, tegenover de teller.
enum TextRoom { small, medium, large }

/// De tekst boven de teller: de huidige stap, de volgende, of een spreuk.
class StepText {
  /// Zo lang voor het einde komt de volgende stap in beeld.
  static const _previewSeconds = 3;

  /// Klein boven de tekst, of niets.
  final String label;
  final String text;
  final TextRoom room;

  const StepText(this.text, {this.label = '', this.room = TextRoom.large});

  factory StepText.of(
    List<WorkoutStep> steps,
    int current,
    int secondsLeft, {
    required String motivation,
    required String praise,
  }) {
    final step = steps[current];
    final next = current + 1 < steps.length ? steps[current + 1] : null;
    if (next != null && _showsNext(step.kind, secondsLeft)) {
      return StepText(next.title.toUpperCase(),
          label: '${step.kind.label} · straks:');
    }
    final name = step.title.toUpperCase();
    return switch (step.kind) {
      StepKind.getReady => StepText(motivation, label: step.kind.label),
      StepKind.cooldown => StepText(praise, label: step.kind.label),
      StepKind.warmup => StepText(name, room: TextRoom.medium),
      _ => StepText(name, room: TextRoom.small),
    };
  }

  /// Tijdens de rust de hele tijd; bij de start en in de opwarming pas op het
  /// einde. Tijdens een oefening telt enkel die oefening.
  static bool _showsNext(StepKind kind, int secondsLeft) => switch (kind) {
        StepKind.rest || StepKind.pause => true,
        StepKind.getReady || StepKind.warmup => secondsLeft <= _previewSeconds,
        StepKind.exercise || StepKind.cooldown => false,
      };
}
