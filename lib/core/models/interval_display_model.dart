class IntervalDisplayModel {
  final int index;

  /// Round this interval belongs to, starting at 0. Null for the intervals
  /// before the first round and after the last one.
  final int? round;

  /// Position of the exercise in its round, starting at 1. 0 for any other
  /// interval, such as a rest.
  final int activeIndex;
  final String name;
  final int seconds;
  final bool showMinutes;

  IntervalDisplayModel({
    required this.index,
    required this.round,
    required this.activeIndex,
    required this.name,
    required this.seconds,
    this.showMinutes = false,
  });
}
