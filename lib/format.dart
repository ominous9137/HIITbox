/// De teller op het scherm: 1:30, of 90 wanneer [showMinutes] uit staat.
String formatClock(int seconds, {required bool showMinutes}) {
  if (!showMinutes || seconds < 60) return '$seconds';
  final rest = (seconds % 60).toString().padLeft(2, '0');
  return '${seconds ~/ 60}:$rest';
}

/// Zoals [formatClock], met een s bij losse seconden.
String formatDuration(int seconds, {required bool showMinutes}) {
  final clock = formatClock(seconds, showMinutes: showMinutes);
  return clock.contains(':') ? clock : '$clock s';
}
