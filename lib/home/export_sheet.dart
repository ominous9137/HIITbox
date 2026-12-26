import 'package:flutter/material.dart';
import 'package:hiitbox/data/timer_files.dart';
import 'package:hiitbox/messages.dart';
import 'package:hiitbox/models/workout_timer.dart';

/// Vraagt of je de timers wilt bewaren of delen, en doet dat.
Future<void> showExportSheet(
    BuildContext context, List<WorkoutTimer> timers) async {
  final export = await showModalBottomSheet<_Export>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final export in _Export.values)
            ListTile(
              leading: Icon(export.icon),
              title: Text(export.label),
              onTap: () => Navigator.pop(context, export),
            ),
        ],
      ),
    ),
  );
  if (export == null) return;

  try {
    final done = await export.run(timers);
    if (done && context.mounted) showMessage(context, export.success);
  } catch (_) {
    if (context.mounted) {
      showMessage(context, 'Exporteren is niet gelukt.', isError: true);
    }
  }
}

enum _Export {
  save(Icons.download, 'Bewaren op dit toestel', 'Bewaard.', saveTimers),
  share(Icons.share, 'Delen', 'Gedeeld.', shareTimers);

  const _Export(this.icon, this.label, this.success, this.run);

  final IconData icon;
  final String label;
  final String success;
  final Future<bool> Function(List<WorkoutTimer>) run;
}
