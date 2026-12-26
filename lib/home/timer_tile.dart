import 'package:flutter/material.dart';
import 'package:hiitbox/format.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// Eén timer in de lijst. Veeg naar links om hem te verwijderen.
class TimerTile extends StatelessWidget {
  final WorkoutTimer timer;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TimerTile({
    super.key,
    required this.timer,
    required this.index,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Dismissible(
      key: ValueKey(timer.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: const Card(
        color: Colors.red,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Icon(Icons.delete, color: Colors.white),
          ),
        ),
      ),
      child: Card(
        color: Color(timer.color),
        child: ListTile(
          onTap: onTap,
          minVerticalPadding: 15,
          title: Text(timer.name),
          titleTextStyle: text.titleLarge?.copyWith(color: Colors.white),
          subtitle: Text(_summary),
          subtitleTextStyle: text.titleSmall?.copyWith(color: Colors.white),
          trailing: ReorderableDragStartListener(
            index: index,
            child: const Icon(Icons.drag_handle, color: Colors.white),
          ),
        ),
      ),
    );
  }

  String get _summary {
    final times = timer.times;
    String format(int seconds) =>
        formatDuration(seconds, showMinutes: timer.showMinutes);
    final rounds = times.rounds > 1 ? '${times.rounds} rondes van ' : '';
    final exercises =
        times.exercises == 1 ? '1 oefening' : '${times.exercises} oefeningen';
    return '$rounds$exercises\n'
        'Oefening ${format(times.work)}, rust ${format(times.rest)}\n'
        'Totaal ${formatDuration(totalSeconds(timer), showMinutes: true)}';
  }
}
