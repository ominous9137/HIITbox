import 'package:hiitbox/models/workout_step.dart';

/// Hoeveel plaats de tekst krijgt, tegenover de teller.
enum TextRoom { small, medium, large }

/// De tekst boven de teller: de huidige stap, de volgende, of een spreuk.
class StepText {
  /// Klein boven en onder de tekst, of niets.
  final String above;
  final String below;
  final String text;
  final TextRoom room;

  const StepText(
    this.text, {
    this.above = '',
    this.below = '',
    this.room = TextRoom.large,
  });

  factory StepText.of(
    List<WorkoutStep> steps,
    int current,
    int secondsLeft, {
    required String motivation,
    required String praise,
  }) {
    final step = steps[current];
    final label = step.kind.label;
    final name = step.title.toUpperCase();
    final next = current + 1 < steps.length
        ? steps[current + 1].title.toUpperCase()
        : '';
    if (next.isNotEmpty && secondsLeft <= _previewSeconds(step)) {
      return StepText(next, above: '$label · straks:');
    }
    return switch (step.kind) {
      StepKind.getReady => StepText(motivation, above: label),
      StepKind.cooldown => StepText(praise, above: label),
      StepKind.pause =>
        StepText(name, below: next.isEmpty ? '' : 'Straks: $next'),
      StepKind.warmup => StepText(name, room: TextRoom.medium),
      _ => StepText(name, room: TextRoom.small),
    };
  }

  /// Zo lang voor het einde staat de volgende stap groot in beeld. De rust is
  /// kort, dus daar is dat de hele tijd. Een oefening kondigt niets aan.
  static int _previewSeconds(WorkoutStep step) => switch (step.kind) {
        StepKind.rest => step.seconds,
        StepKind.pause => 5,
        StepKind.getReady || StepKind.warmup => 3,
        StepKind.exercise || StepKind.cooldown => -1,
      };
}
