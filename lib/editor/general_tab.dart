import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hiitbox/editor/number_fields.dart';
import 'package:hiitbox/editor/timer_draft.dart';
import 'package:hiitbox/models/time_settings.dart';
import 'package:hiitbox/settings/color_dialog.dart';
import 'package:provider/provider.dart';

/// De naam, het uitzicht en alle tijden van de timer.
class GeneralTab extends StatelessWidget {
  const GeneralTab({super.key});

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<TimerDraft>();
    // Geen ListView: die gooit velden buiten beeld weg terwijl je typt.
    return SingleChildScrollView(
      // Onderaan blijft er plaats voor de knop.
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._appearance(context, draft),
          const _Heading('Opwarming'),
          ..._warmup(draft),
          const _Heading('Oefeningen'),
          ..._exercises(draft),
          const _Heading('Einde'),
          _time(draft, 'cooldown', Icons.ac_unit, 'Cooling-down',
              draft.timer.times.cooldown, (t, s) => t.copyWith(cooldown: s)),
        ],
      ),
    );
  }

  List<Widget> _appearance(BuildContext context, TimerDraft draft) {
    final timer = draft.timer;
    final color = Color(timer.color);
    return [
      Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          key: const Key('name'),
          initialValue: timer.name,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontSize: 24),
          decoration: const InputDecoration(hintText: 'Naam van de timer'),
          onChanged: (name) => draft.change(draft.timer.copyWith(name: name)),
        ),
      ),
      ListTile(
        key: const Key('color'),
        leading: const Icon(Icons.color_lens),
        title: const Text('Kleur'),
        trailing: ColorDot(color),
        onTap: () async {
          final picked = await pickColor(context, color);
          if (picked == null) return;
          draft.change(draft.timer.copyWith(color: picked.toARGB32()));
        },
      ),
      SwitchListTile(
        key: const Key('show-minutes'),
        secondary: const Icon(Icons.timer_outlined),
        title: const Text('Minuten tonen'),
        subtitle: Text(timer.showMinutes ? 'Zoals 1:42' : 'Zoals 102 s'),
        value: timer.showMinutes,
        onChanged: (value) =>
            draft.change(draft.timer.copyWith(showMinutes: value)),
      ),
    ];
  }

  List<Widget> _warmup(TimerDraft draft) {
    final times = draft.timer.times;
    return [
      _time(draft, 'get-ready', Icons.flag, 'Maak je klaar', times.getReady,
          (t, s) => t.copyWith(getReady: s)),
      CountRow(
        key: const Key('warmup-exercises'),
        icon: Icons.format_list_numbered,
        title: 'Aantal oefeningen',
        value: times.warmupExercises,
        onChanged: (count) => draft.changeTimes(
            draft.timer.times.copyWith(warmupExercises: max(count, 1))),
      ),
      _time(draft, 'warmup', Icons.emoji_people, 'Tijd per oefening',
          times.warmup, (t, s) => t.copyWith(warmup: s)),
      _time(draft, 'warmup-pause', Icons.snooze, 'Pauze na de opwarming',
          times.pauseAfterWarmup, (t, s) => t.copyWith(pauseAfterWarmup: s),
          enabled: times.warmup > 0),
    ];
  }

  List<Widget> _exercises(TimerDraft draft) {
    final times = draft.timer.times;
    return [
      CountRow(
        key: const Key('rounds'),
        icon: Icons.replay,
        title: 'Aantal rondes',
        value: times.rounds,
        onChanged: (count) =>
            draft.change(draft.timer.withRounds(max(count, 1))),
      ),
      CountRow(
        key: const Key('exercises'),
        icon: Icons.format_list_numbered,
        title: 'Oefeningen per ronde',
        value: times.exercises,
        onChanged: (count) =>
            draft.changeTimes(draft.timer.times.copyWith(exercises: count)),
      ),
      _time(draft, 'work', Icons.fitness_center, 'Tijd per oefening',
          times.work, (t, s) => t.copyWith(work: s)),
      _time(draft, 'rest', Icons.timer, 'Rust tussen oefeningen', times.rest,
          (t, s) => t.copyWith(rest: s)),
      _time(draft, 'round-pause', Icons.snooze, 'Pauze tussen rondes',
          times.pauseBetweenRounds, (t, s) => t.copyWith(pauseBetweenRounds: s),
          enabled: times.rounds > 1),
    ];
  }

  Widget _time(
    TimerDraft draft,
    String key,
    IconData icon,
    String title,
    int seconds,
    TimeSettings Function(TimeSettings times, int seconds) change, {
    bool enabled = true,
  }) {
    return TimeRow(
      key: Key(key),
      icon: icon,
      title: title,
      seconds: seconds,
      showMinutes: draft.timer.showMinutes,
      enabled: enabled,
      onChanged: (value) => draft.changeTimes(change(draft.timer.times, value)),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
        child: Text(text, style: Theme.of(context).textTheme.titleLarge),
      );
}
