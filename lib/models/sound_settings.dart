/// De momenten waarop een geluid klinkt, met de naam in het bewaarde bestand
/// en het geluid van een nieuwe timer.
enum SoundMoment {
  work('workSound', 'Start van een oefening', 'short-whistle'),
  halfway('halfwaySound', 'Halverwege een oefening', 'short-halfway-beep'),
  rest('restSound', 'Start van de rust', 'short-rest-beep'),
  pause('breakSound', 'Start van een pauze', 'horn'),
  countdown('countdownSound', 'Laatste drie seconden', 'countdown-beep'),
  end('endSound', 'Einde van de workout', 'long-bell');

  const SoundMoment(this.key, this.label, this.standard);

  final String key;
  final String label;
  final String standard;
}

/// Het gekozen geluid per moment. Een lege naam is geen geluid.
class SoundSettings {
  final Map<SoundMoment, String> _sounds;

  const SoundSettings([this._sounds = const {}]);

  factory SoundSettings.fromJson(Map<String, dynamic> json) {
    return SoundSettings({
      for (final moment in SoundMoment.values)
        if (json[moment.key] case final String sound)
          moment: sound == 'none' ? '' : sound,
    });
  }

  String operator [](SoundMoment moment) => _sounds[moment] ?? moment.standard;

  SoundSettings change(SoundMoment moment, String sound) =>
      SoundSettings({..._sounds, moment: sound});

  Map<String, dynamic> toJson() => {
        for (final moment in SoundMoment.values) moment.key: this[moment],
      };
}
