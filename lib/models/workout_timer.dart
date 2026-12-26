import 'dart:math';

import 'package:hiitbox/models/sound_settings.dart';
import 'package:hiitbox/models/time_settings.dart';
import 'package:uuid/uuid.dart';

/// Een timer zoals je hem instelt en bewaart.
class WorkoutTimer {
  static const _blue = 0xFF2196F3;

  /// Zo heet een oefening zonder naam in timers van OpenHIIT.
  static const _unnamed = 'Work';

  final String id;
  final String name;
  final int color;

  /// Tijden tonen als 1:30 in plaats van 90.
  final bool showMinutes;
  final TimeSettings times;
  final SoundSettings sounds;
  final List<String> warmupNames;

  /// De namen per ronde. Er kunnen er meer in staan dan de timer nodig heeft:
  /// zo zijn ze niet weg als je een aantal opnieuw intikt.
  final List<List<String>> exerciseNames;

  const WorkoutTimer({
    required this.id,
    this.name = '',
    this.color = _blue,
    this.showMinutes = true,
    this.times = const TimeSettings(),
    this.sounds = const SoundSettings(),
    this.warmupNames = const [],
    this.exerciseNames = const [],
  });

  factory WorkoutTimer.create() => WorkoutTimer(id: const Uuid().v4());

  factory WorkoutTimer.fromJson(Map<String, dynamic> json) {
    final times = TimeSettings.fromJson(
        json['timeSettings'] ?? const {}, json['activeIntervals'] ?? 0);
    return WorkoutTimer(
      id: json['id'],
      name: json['name'] ?? '',
      color: json['color'] ?? _blue,
      showMinutes: json['showMinutes'] == 1,
      times: times,
      sounds: SoundSettings.fromJson(json['soundSettings'] ?? const {}),
      warmupNames: _readNames(json['warmupActivities']),
      exerciseNames: _splitRounds(_readNames(json['activities']), times),
    );
  }

  static List<String> _readNames(dynamic names) => [
        for (final name in names ?? const [])
          name == _unnamed ? '' : name as String,
      ];

  /// In het bestand staan de rondes na elkaar. OpenHIIT kent maar één lijst
  /// namen; die geldt dan voor elke ronde.
  static List<List<String>> _splitRounds(
      List<String> names, TimeSettings times) {
    if (names.isEmpty) return const [];
    final size = times.exercises;
    final perRound = names.length == times.rounds * size;
    return [
      for (int round = 0; round < times.rounds; round++)
        perRound ? names.sublist(round * size, (round + 1) * size) : [...names],
    ];
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'showMinutes': showMinutes ? 1 : 0,
        'activeIntervals': times.exercises,
        'warmupActivities': [
          for (int i = 0; i < times.warmupExercises; i++) warmupName(i),
        ],
        'activities': [
          for (int round = 0; round < times.rounds; round++)
            for (int i = 0; i < times.exercises; i++) exerciseName(round, i),
        ],
        // OpenHIIT heeft per timer een eigen id nodig bij deze instellingen.
        'timeSettings': {'id': id, 'timerId': id, ...times.toJson()},
        'soundSettings': {'id': id, 'timerId': id, ...sounds.toJson()},
      };

  /// De ingevulde naam, of niets. Rondes en posities tellen vanaf 0.
  String warmupName(int index) => _nameAt(warmupNames, index);

  String exerciseName(int round, int index) =>
      round < exerciseNames.length ? _nameAt(exerciseNames[round], index) : '';

  static String _nameAt(List<String> names, int index) =>
      index < names.length ? names[index] : '';

  WorkoutTimer nameWarmup(int index, String name) =>
      copyWith(warmupNames: _withName(warmupNames, index, name));

  WorkoutTimer nameExercise(int round, int index, String name) {
    final names = [
      for (int i = 0; i < max(exerciseNames.length, round + 1); i++)
        i < exerciseNames.length ? exerciseNames[i] : const <String>[],
    ];
    names[round] = _withName(names[round], index, name);
    return copyWith(exerciseNames: names);
  }

  static List<String> _withName(List<String> names, int index, String name) => [
        for (int i = 0; i < max(names.length, index + 1); i++)
          i == index ? name.trim() : _nameAt(names, i),
      ];

  /// Een nieuwe ronde begint met de namen van de eerste ronde.
  WorkoutTimer withRounds(int rounds) => copyWith(
        times: times.copyWith(rounds: rounds),
        exerciseNames: exerciseNames.isEmpty
            ? exerciseNames
            : [
                ...exerciseNames,
                for (int i = exerciseNames.length; i < rounds; i++)
                  [...exerciseNames.first],
              ],
      );

  /// Geeft elke ronde de namen van [round].
  WorkoutTimer copyRound(int round) {
    final names = [
      for (int i = 0; i < times.exercises; i++) exerciseName(round, i),
    ];
    return copyWith(
        exerciseNames: [for (int i = 0; i < times.rounds; i++) names]);
  }

  /// Of [copyRound] een naam vervangt die je zelf invulde.
  bool copyRoundReplacesNames(int round) {
    for (int r = 0; r < times.rounds; r++) {
      for (int i = 0; i < times.exercises; i++) {
        final name = exerciseName(r, i);
        if (name.isNotEmpty && name != exerciseName(round, i)) return true;
      }
    }
    return false;
  }

  /// Dezelfde timer onder een andere id, om naast deze te bewaren.
  WorkoutTimer duplicate() =>
      copyWith(id: const Uuid().v4(), name: '$name (kopie)');

  WorkoutTimer copyWith({
    String? id,
    String? name,
    int? color,
    bool? showMinutes,
    TimeSettings? times,
    SoundSettings? sounds,
    List<String>? warmupNames,
    List<List<String>>? exerciseNames,
  }) {
    return WorkoutTimer(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      showMinutes: showMinutes ?? this.showMinutes,
      times: times ?? this.times,
      sounds: sounds ?? this.sounds,
      warmupNames: warmupNames ?? this.warmupNames,
      exerciseNames: exerciseNames ?? this.exerciseNames,
    );
  }
}
