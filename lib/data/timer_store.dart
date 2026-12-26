import 'dart:convert';

import 'package:hiitbox/models/workout_timer.dart';
import 'package:sqflite/sqflite.dart';

/// Bewaart de timers op het toestel, elk als één stuk JSON.
class TimerStore {
  static const fileName = 'core1.db';
  static const _version = 9;
  static const _table = 'Timers';

  Future<Database>? _database;

  Future<Database> get _open => _database ??= openDatabase(
        fileName,
        version: _version,
        onCreate: (db, _) => _createTable(db),
        onUpgrade: (db, _, __) => _upgrade(db),
      );

  Future<List<WorkoutTimer>> load() async {
    final rows = await (await _open).query(_table, orderBy: 'position');
    return [
      for (final row in rows)
        WorkoutTimer.fromJson(jsonDecode(row['json'] as String)),
    ];
  }

  /// Schrijft de hele lijst in één keer, zodat er nooit een halve staat.
  Future<void> save(List<WorkoutTimer> timers) async {
    await (await _open).transaction((txn) async {
      await txn.delete(_table);
      await _insert(txn, timers);
    });
  }

  static Future<void> _createTable(DatabaseExecutor db) => db.execute(
      'CREATE TABLE $_table(id TEXT PRIMARY KEY, position INTEGER, json TEXT)');

  static Future<void> _insert(
      DatabaseExecutor db, List<WorkoutTimer> timers) async {
    for (final (position, timer) in timers.indexed) {
      await db.insert(_table, {
        'id': timer.id,
        'position': position,
        'json': jsonEncode(timer.toJson()),
      });
    }
  }

  /// Tot versie 8 stond een timer verspreid over drie tabellen, zoals in
  /// OpenHIIT. Die tabellen blijven staan als reservekopie.
  static Future<void> _upgrade(Database db) async {
    await _createTable(db);
    final times = await _byTimer(db, 'TimeSettingsTable');
    final sounds = await _byTimer(db, 'SoundSettingsTable');
    final rows = await db.query('TimerTable', orderBy: 'timerIndex');
    await _insert(db, [
      for (final row in rows)
        WorkoutTimer.fromJson({
          ...row,
          'activities': jsonDecode(row['activities'] as String? ?? '[]'),
          'timeSettings': times[row['id']],
          'soundSettings': sounds[row['id']],
        }),
    ]);
  }

  static Future<Map<Object?, Map<String, Object?>>> _byTimer(
      Database db, String table) async {
    return {for (final row in await db.query(table)) row['timerId']: row};
  }
}
