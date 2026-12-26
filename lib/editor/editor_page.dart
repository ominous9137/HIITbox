import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hiitbox/data/timer_list.dart';
import 'package:hiitbox/editor/exercises_tab.dart';
import 'package:hiitbox/editor/general_tab.dart';
import 'package:hiitbox/editor/sounds_tab.dart';
import 'package:hiitbox/editor/timer_draft.dart';
import 'package:hiitbox/home/export_sheet.dart';
import 'package:hiitbox/messages.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:hiitbox/workout/workout_page.dart';
import 'package:provider/provider.dart';

/// Het scherm waar je een timer instelt, bewaart en start.
class EditorPage extends StatefulWidget {
  final WorkoutTimer timer;

  const EditorPage(this.timer, {super.key});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage>
    with SingleTickerProviderStateMixin {
  late final TimerList _list = context.read();
  late final TimerDraft _draft =
      TimerDraft(widget.timer, saved: _list.contains(widget.timer.id));
  late final _tabs = TabController(length: 3, vsync: this);

  /// Naar beneden scrollen maakt de knop klein, zodat hij niets bedekt.
  bool _wideButton = true;

  @override
  void dispose() {
    _tabs.dispose();
    _draft.dispose();
    super.dispose();
  }

  /// Geeft terug of het bewaren lukte.
  Future<bool> _save() async {
    if (_draft.saved) return true;
    final problem = _draft.problem;
    if (problem != null) {
      _tabs.animateTo(0);
      showMessage(context, problem, isError: true);
      return false;
    }
    final timer = _draft.timer;
    await _list.put(timer);
    // Wie intussen verder typte, moet nog eens bewaren.
    if (mounted && identical(timer, _draft.timer)) _draft.markSaved();
    return true;
  }

  void _start() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => WorkoutPage(_draft.timer)));

  Future<void> _copy() async {
    if (!await _save()) return;
    await _list.put(_draft.timer.duplicate());
    if (mounted) Navigator.pop(context);
  }

  Future<void> _export() async {
    if (await _save() && mounted) {
      await showExportSheet(context, [_draft.timer]);
    }
  }

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: 'Timer verwijderen?',
      text: 'Je kunt dit niet ongedaan maken.',
      action: 'Verwijderen',
    );
    if (!sure) return;
    await _list.remove(_draft.timer.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _draft,
      child: Scaffold(
        appBar: _appBar(),
        body: NotificationListener<UserScrollNotification>(
          onNotification: _onScroll,
          child: TabBarView(
            controller: _tabs,
            children: const [GeneralTab(), SoundsTab(), ExercisesTab()],
          ),
        ),
        floatingActionButton: Consumer<TimerDraft>(
          builder: (context, draft, _) => _mainButton(draft.saved),
        ),
      ),
    );
  }

  bool _onScroll(UserScrollNotification scroll) {
    if (scroll.metrics.axis == Axis.vertical &&
        scroll.direction != ScrollDirection.idle) {
      setState(() => _wideButton = scroll.direction == ScrollDirection.forward);
    }
    return false;
  }

  /// Dwars is er weinig hoogte; dan staan de tabbladen in de titelbalk.
  AppBar _appBar() {
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    Tab tab(String key, String text, IconData icon) =>
        Tab(key: Key(key), text: text, icon: landscape ? null : Icon(icon));
    final tabs = TabBar(
      controller: _tabs,
      tabs: [
        tab('general-tab', 'Timer', Icons.timer),
        tab('sounds-tab', 'Geluiden', Icons.music_note),
        tab('exercises-tab', 'Oefeningen', Icons.fitness_center),
      ],
    );
    return AppBar(
      title: landscape ? tabs : null,
      bottom: landscape ? null : tabs,
      actions: [_menu()],
    );
  }

  Widget _menu() {
    PopupMenuItem<VoidCallback> item(
            IconData icon, String text, VoidCallback action) =>
        PopupMenuItem(
          value: action,
          child: ListTile(leading: Icon(icon), title: Text(text)),
        );
    return PopupMenuButton<VoidCallback>(
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        item(Icons.content_copy, 'Kopiëren', _copy),
        item(Icons.share, 'Exporteren', _export),
        item(Icons.delete, 'Verwijderen', _delete),
      ],
    );
  }

  Widget _mainButton(bool saved) => FloatingActionButton.extended(
        key: const Key('main-button'),
        onPressed: saved ? _start : _save,
        backgroundColor: saved ? Colors.green : Colors.blue,
        foregroundColor: Colors.white,
        isExtended: _wideButton,
        icon: Icon(saved ? Icons.play_arrow : Icons.save),
        label: Text(saved ? 'Start' : 'Bewaren'),
      );
}
