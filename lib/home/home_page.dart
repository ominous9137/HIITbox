import 'package:flutter/material.dart';
import 'package:hiitbox/data/timer_files.dart';
import 'package:hiitbox/data/timer_list.dart';
import 'package:hiitbox/editor/editor_page.dart';
import 'package:hiitbox/home/export_sheet.dart';
import 'package:hiitbox/home/home_actions.dart';
import 'package:hiitbox/home/timer_tile.dart';
import 'package:hiitbox/messages.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:hiitbox/settings/settings_page.dart';
import 'package:provider/provider.dart';

/// Het startscherm met al je timers.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TimerList _list = context.read();
  late final Future<void> _loading = _list.load();

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        // Zonder lijst ook geen knoppen: bewaren zou de timers overschrijven.
        if (snapshot.hasError) {
          return Scaffold(
              body: _Notice('Je timers openen lukt niet', '${snapshot.error}'));
        }
        return _buildLoaded(context.watch<TimerList>().timers);
      },
    );
  }

  /// Knoppen onderaan, of links als het toestel dwars ligt.
  Widget _buildLoaded(List<WorkoutTimer> timers) {
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final actions = HomeActions(
      vertical: landscape,
      onNew: () => _open(EditorPage(WorkoutTimer.create())),
      onImport: _import,
      onExport: timers.isEmpty ? null : () => showExportSheet(context, timers),
      onSettings: () => _open(const SettingsPage()),
    );
    final list = timers.isEmpty
        ? const _Notice('Nog geen timers', 'Tik op Nieuw om te beginnen.')
        : _buildList(timers);

    if (landscape) {
      return Scaffold(
        body: SafeArea(
          child: Row(children: [actions, Expanded(child: list)]),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('HIITbox')),
      body: list,
      bottomNavigationBar: SafeArea(child: actions),
    );
  }

  Widget _buildList(List<WorkoutTimer> timers) {
    return ReorderableListView.builder(
      itemCount: timers.length,
      onReorderItem: _list.move,
      buildDefaultDragHandles: false,
      itemBuilder: (context, index) => TimerTile(
        key: ValueKey(timers[index].id),
        timer: timers[index],
        index: index,
        onTap: () => _open(EditorPage(timers[index])),
        onDelete: () => _delete(index, timers[index]),
      ),
    );
  }

  void _delete(int index, WorkoutTimer timer) {
    _list.remove(timer.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${timer.name} is verwijderd'),
        behavior: SnackBarBehavior.floating,
        persist: false,
        action: SnackBarAction(
          label: 'Ongedaan maken',
          onPressed: () => _list.insert(index, timer),
        ),
      ));
  }

  Future<void> _import() async {
    final List<WorkoutTimer>? picked;
    try {
      picked = await pickTimers();
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Dit bestand bevat geen timers.', isError: true);
      }
      return;
    }
    if (picked == null) return;

    final accepted = <WorkoutTimer>[];
    for (final timer in picked) {
      if (!_list.contains(timer.id)) {
        accepted.add(timer);
      } else if (await _wantsCopy(timer)) {
        accepted.add(timer.duplicate());
      }
    }
    await _list.addAll(accepted);
    if (!mounted) return;
    showMessage(
        context,
        switch (accepted.length) {
          0 => 'Niets geïmporteerd.',
          1 => '1 timer geïmporteerd.',
          final count => '$count timers geïmporteerd.',
        });
  }

  Future<bool> _wantsCopy(WorkoutTimer timer) async =>
      mounted &&
      await confirm(
        context,
        title: timer.name,
        text: 'Deze timer heb je al. Wil je er een kopie van?',
        action: 'Kopie maken',
        cancel: 'Overslaan',
      );
}

/// Een korte uitleg in het midden van een leeg scherm.
class _Notice extends StatelessWidget {
  final String title;
  final String text;

  const _Notice(this.title, this.text);

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(text, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}
