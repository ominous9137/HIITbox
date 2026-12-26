import 'package:flutter/material.dart';
import 'package:openhiit/core/models/interval_display_model.dart';
import 'package:openhiit/core/providers/timer_creation_provider/timer_creation_provider.dart';
import 'package:openhiit/core/utils/interval_calculation.dart';
import 'package:openhiit/features/edit_timer/ui/widgets/start_save_toggle.dart';
import 'package:openhiit/features/edit_timer/ui/widgets/tabs/editor_tab/widgets/interval_list_tile.dart';
import 'package:provider/provider.dart';

/// Shows the full workout, round by round, with a name field per exercise.
///
class EditorTab extends StatefulWidget {
  final ValueChanged<StartSaveState> onEdited;
  final ScrollController scrollController;

  const EditorTab({
    super.key,
    required this.onEdited,
    required this.scrollController,
  });

  @override
  State<EditorTab> createState() => _EditorTabState();
}

class _EditorTabState extends State<EditorTab> {
  /// Goes up when names change outside their own field, to rebuild the fields.
  int _revision = 0;

  Future<void> _copyRound(int round) async {
    final provider = context.read<TimerCreationProvider>();

    if (provider.copyRoundOverwrites(round)) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Copy round ${round + 1}?'),
          content: const Text(
              'This replaces the exercise names in all other rounds.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Copy'),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
    }

    provider.copyRoundToAll(round);
    setState(() => _revision++);
    widget.onEdited(StartSaveState.save);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TimerCreationProvider>();
    final timer = provider.timer;
    final items = generateIntervalDisplaysForTimer(timer);

    return ListView.builder(
      controller: widget.scrollController,
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        // Room for the save button.
        if (index == items.length) return const SizedBox(height: 80);

        final interval = items[index];
        final round = interval.round;
        final tile = _buildTile(provider, interval);

        final startsRound =
            round != null && (index == 0 || items[index - 1].round != round);
        if (!startsRound || timer.rounds == 1) return tile;

        return Column(
          children: [
            _RoundHeader(
              round: round,
              rounds: timer.rounds,
              onCopy: () => _copyRound(round),
            ),
            tile,
          ],
        );
      },
    );
  }

  Widget _buildTile(
      TimerCreationProvider provider, IntervalDisplayModel interval) {
    if (interval.activeIndex == 0) {
      return IntervalListTile(
        interval: interval,
        backgroundColor: getIntervalColor(interval.name).withAlpha(200),
      );
    }

    final round = interval.round!;
    final position = interval.activeIndex - 1;
    final activity = round * provider.timer.activeIntervals + position;

    return IntervalListTile(
      key: ValueKey('$round-$position-$_revision'),
      formFieldKey: 'activity-$activity',
      interval: interval,
      // Not interval.name: that is from before the last key presses, and this
      // field is built again when it scrolls back into view.
      initialName: provider.timer.activityName(round, position),
      backgroundColor: Colors.green.withAlpha(200),
      onNameChanged: (name) {
        provider.setActivity(round, position, name);
        widget.onEdited(StartSaveState.save);
      },
    );
  }
}

class _RoundHeader extends StatelessWidget {
  final int round;
  final int rounds;
  final VoidCallback onCopy;

  const _RoundHeader({
    required this.round,
    required this.rounds,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 16, 5, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Round ${round + 1} of $rounds',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton.icon(
            key: Key('copy-round-$round'),
            onPressed: onCopy,
            icon: const Icon(Icons.copy_all),
            label: const Text('Copy to all rounds'),
          ),
        ],
      ),
    );
  }
}
