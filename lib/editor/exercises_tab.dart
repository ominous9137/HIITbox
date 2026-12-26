import 'package:flutter/material.dart';
import 'package:hiitbox/editor/step_tile.dart';
import 'package:hiitbox/editor/timer_draft.dart';
import 'package:hiitbox/messages.dart';
import 'package:hiitbox/models/workout_step.dart';
import 'package:provider/provider.dart';

/// De volledige workout, met een naamveld voor elke oefening.
class ExercisesTab extends StatefulWidget {
  const ExercisesTab({super.key});

  @override
  State<ExercisesTab> createState() => _ExercisesTabState();
}

class _ExercisesTabState extends State<ExercisesTab> {
  /// Gaat omhoog na het kopiëren, zodat de velden de nieuwe namen tonen.
  int _copies = 0;

  Future<void> _copyRound(int round) async {
    final draft = context.read<TimerDraft>();
    if (draft.timer.copyRoundReplacesNames(round)) {
      final sure = await confirm(
        context,
        title: 'Ronde ${round + 1} kopiëren?',
        text: 'Dit vervangt de namen in alle andere rondes.',
        action: 'Kopiëren',
      );
      if (!sure || !mounted) return;
    }
    draft.change(draft.timer.copyRound(round));
    setState(() => _copies++);
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<TimerDraft>();
    final timer = draft.timer;
    final steps = buildSteps(timer);

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: steps.length,
      itemBuilder: (context, index) {
        final step = steps[index];
        final tile = StepTile(
          key: ValueKey((step.kind, step.round, step.index, index, _copies)),
          step: step,
          showMinutes: timer.showMinutes,
          onNamed: switch (step.kind) {
            StepKind.warmup => (name) =>
                draft.change(draft.timer.nameWarmup(step.index, name)),
            StepKind.exercise => (name) => draft
                .change(draft.timer.nameExercise(step.round, step.index, name)),
            _ => null,
          },
        );
        final startsRound = step.kind == StepKind.exercise && step.index == 0;
        if (!startsRound || timer.times.rounds == 1) return tile;
        return Column(
          children: [
            _RoundHeader(
              step.round,
              timer.times.rounds,
              onCopy: () => _copyRound(step.round),
            ),
            tile,
          ],
        );
      },
    );
  }
}

class _RoundHeader extends StatelessWidget {
  final int round;
  final int rounds;
  final VoidCallback onCopy;

  const _RoundHeader(this.round, this.rounds, {required this.onCopy});

  @override
  Widget build(BuildContext context) => ListTile(
        title: Text(
          'Ronde ${round + 1} van $rounds',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        trailing: TextButton.icon(
          key: Key('copy-round-$round'),
          onPressed: onCopy,
          icon: const Icon(Icons.copy_all),
          label: const Text('Naar alle rondes'),
        ),
      );
}
