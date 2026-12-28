import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/data/timer_store.dart';
import 'package:hiitbox/models/workout_timer.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'example_timer.dart';

void main() {
  late Directory folder;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    databaseFactory = databaseFactoryFfiNoIsolate;
    folder = await Directory.systemTemp.createTemp('hiitbox');
    await databaseFactory.setDatabasesPath(folder.path);
  });

  tearDown(() async {
    await databaseFactory
        .deleteDatabase(join(folder.path, TimerStore.fileName));
    await folder.delete(recursive: true);
  });

  test('bewaart de timers in volgorde', () async {
    final first = exampleTimer().copyWith(id: 'b', name: 'Eerste');
    final second = exampleTimer().copyWith(id: 'a', name: 'Tweede');
    final store = TimerStore();
    await store.save([second]);
    await store.save([first, second]);

    final loaded = await TimerStore().load();
    expect(loaded.map((timer) => timer.name), ['Eerste', 'Tweede']);
    expect(loaded.first.toJson(), first.toJson());
  });

  test('neemt timers en namen over uit versie 8', () async {
    final names = [for (int i = 0; i < 18; i++) 'Oefening $i'];
    final old = openHiitJson(activities: names);
    await _createVersion8(join(folder.path, TimerStore.fileName), [
      old,
      {...openHiitJson(), 'id': 'other', 'name': 'Eerste', 'timerIndex': 0},
    ]);

    final timers = await TimerStore().load();
    expect(timers.map((timer) => timer.name), ['Eerste', 'WOD']);
    final expected = WorkoutTimer.fromJson(old);
    expect(
        timers.last.toJson(),
        expected
            .copyWith(times: expected.times.copyWith(getReady: 20))
            .toJson());
    expect(timers.last.exerciseName(2, 5), 'Oefening 17');
  });

  test('verlengt het klaarmaken uit versie 9, niet je eigen keuze', () async {
    WorkoutTimer withGetReady(String id, int seconds) {
      final timer = exampleTimer();
      return timer.copyWith(
          id: id, times: timer.times.copyWith(getReady: seconds));
    }

    final own = withGetReady('b', 15);
    await _createVersion9(
        join(folder.path, TimerStore.fileName), [withGetReady('a', 10), own]);

    final timers = await TimerStore().load();
    expect(timers.first.toJson(), withGetReady('a', 20).toJson());
    expect(timers.last.toJson(), own.toJson());
  });
}

/// Het bestand zoals HIITbox 1.8.0 het maakte.
Future<void> _createVersion9(String path, List<WorkoutTimer> timers) async {
  final db = await databaseFactory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 9,
      onCreate: (db, _) => db.execute('CREATE TABLE Timers('
          'id TEXT PRIMARY KEY, position INTEGER, json TEXT)'),
    ),
  );
  for (final (position, timer) in timers.indexed) {
    await db.insert('Timers', {
      'id': timer.id,
      'position': position,
      'json': jsonEncode(timer.toJson()),
    });
  }
  await db.close();
}

/// Het bestand zoals HIITbox 1.7.0 het maakte.
Future<void> _createVersion8(
    String path, List<Map<String, dynamic>> timers) async {
  final db = await databaseFactory.openDatabase(
    path,
    options: OpenDatabaseOptions(
      version: 8,
      onCreate: (db, _) async {
        await db.execute('CREATE TABLE IntervalTable(id TEXT PRIMARY KEY)');
        await db.execute('CREATE TABLE TimerTable(id TEXT PRIMARY KEY, '
            'name TEXT, timerIndex INTEGER, totalTime INTEGER, '
            'intervals INTEGER, activeIntervals INTEGER, activities TEXT, '
            'showMinutes INTEGER, color INTEGER)');
        await db.execute('CREATE TABLE TimeSettingsTable(id TEXT PRIMARY KEY, '
            'timerId TEXT, getReadyTime INTEGER, workTime INTEGER, '
            'restTime INTEGER, breakTime INTEGER, warmupTime INTEGER, '
            'cooldownTime INTEGER, restarts INTEGER)');
        await db.execute('CREATE TABLE SoundSettingsTable(id TEXT PRIMARY KEY, '
            'timerId TEXT, workSound TEXT, restSound TEXT, halfwaySound TEXT, '
            'endSound TEXT, countdownSound TEXT, breakSound TEXT)');
      },
    ),
  );
  for (final timer in timers) {
    final id = timer['id'];
    Map<String, dynamic> settings(String key) =>
        {...timer[key], 'id': '$id-$key', 'timerId': id};
    await db.insert('TimerTable', {
      for (final MapEntry(:key, :value) in timer.entries)
        if (value is! Map) key: key == 'activities' ? jsonEncode(value) : value,
    });
    await db.insert('TimeSettingsTable', settings('timeSettings'));
    await db.insert('SoundSettingsTable', settings('soundSettings'));
  }
  await db.close();
}
