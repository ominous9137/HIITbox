/// Alle tijden en aantallen van een timer. Tijden zijn in seconden.
class TimeSettings {
  final int getReady;

  /// Het aantal oefeningen in de opwarming, en de tijd per oefening.
  final int warmupExercises;
  final int warmup;
  final int pauseAfterWarmup;

  final int rounds;
  final int exercises;
  final int work;
  final int rest;
  final int pauseBetweenRounds;
  final int cooldown;

  const TimeSettings({
    this.getReady = 10,
    this.warmupExercises = 1,
    this.warmup = 0,
    this.pauseAfterWarmup = 0,
    this.rounds = 1,
    this.exercises = 0,
    this.work = 0,
    this.rest = 0,
    this.pauseBetweenRounds = 0,
    this.cooldown = 0,
  });

  /// De namen in [json] komen van OpenHIIT, zodat we die timers kunnen lezen.
  /// Daar telt `restarts` de rondes na de eerste.
  factory TimeSettings.fromJson(Map<String, dynamic> json, int exercises) {
    return TimeSettings(
      getReady: json['getReadyTime'] ?? 0,
      warmupExercises: json['warmupExercises'] ?? 1,
      warmup: json['warmupTime'] ?? 0,
      pauseAfterWarmup: json['warmupPause'] ?? 0,
      rounds: (json['restarts'] ?? 0) + 1,
      exercises: exercises,
      work: json['workTime'] ?? 0,
      rest: json['restTime'] ?? 0,
      pauseBetweenRounds: json['breakTime'] ?? 0,
      cooldown: json['cooldownTime'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'getReadyTime': getReady,
        'warmupExercises': warmupExercises,
        'warmupTime': warmup,
        'warmupPause': pauseAfterWarmup,
        'restarts': rounds - 1,
        'workTime': work,
        'restTime': rest,
        'breakTime': pauseBetweenRounds,
        'cooldownTime': cooldown,
      };

  TimeSettings copyWith({
    int? getReady,
    int? warmupExercises,
    int? warmup,
    int? pauseAfterWarmup,
    int? rounds,
    int? exercises,
    int? work,
    int? rest,
    int? pauseBetweenRounds,
    int? cooldown,
  }) {
    return TimeSettings(
      getReady: getReady ?? this.getReady,
      warmupExercises: warmupExercises ?? this.warmupExercises,
      warmup: warmup ?? this.warmup,
      pauseAfterWarmup: pauseAfterWarmup ?? this.pauseAfterWarmup,
      rounds: rounds ?? this.rounds,
      exercises: exercises ?? this.exercises,
      work: work ?? this.work,
      rest: rest ?? this.rest,
      pauseBetweenRounds: pauseBetweenRounds ?? this.pauseBetweenRounds,
      cooldown: cooldown ?? this.cooldown,
    );
  }
}
