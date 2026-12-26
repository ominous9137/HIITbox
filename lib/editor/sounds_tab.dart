import 'package:flutter/material.dart';
import 'package:hiitbox/editor/timer_draft.dart';
import 'package:hiitbox/models/sound_settings.dart';
import 'package:openhiit_audioplayers/openhiit_audioplayers.dart';
import 'package:provider/provider.dart';

/// De geluiden in het pakket van de teller, met hun naam in de app.
const _sounds = {
  '': 'Geen geluid',
  'short-rest-beep': 'Piep',
  'long-rest-beep': 'Snelle piepjes',
  'halfway-beep2': 'Lange piepjes',
  'countdown-beep': 'Aftelpiep',
  'harsh-beep': 'Felle piep',
  'harsh-beep-sequence': 'Felle piepjes',
  'short-halfway-beep': 'Blip',
  'long-halfway-beep': 'Reeks blips',
  'short-whistle': 'Kort fluitje',
  'long-whistle': 'Lang fluitje',
  'ding': 'Ting',
  'ding-sequence': 'Reeks tings',
  'long-bell': 'Lange bel',
  'horn': 'Toeter',
  'thunk': 'Plof',
};

/// Kies per moment een geluid. Je hoort het meteen.
class SoundsTab extends StatefulWidget {
  const SoundsTab({super.key});

  @override
  State<SoundsTab> createState() => _SoundsTabState();
}

class _SoundsTabState extends State<SoundsTab> {
  final _player = AudioPlayer()
    ..audioCache = AudioCache(prefix: 'packages/background_hiit_timer/assets/');

  @override
  void initState() {
    super.initState();
    // Je muziek speelt gewoon verder.
    AudioPlayer.global.setAudioContext(
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _choose(SoundMoment moment, String sound) {
    context.read<TimerDraft>().changeSound(moment, sound);
    if (sound.isNotEmpty) _player.play(AssetSource('audio/$sound.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    final sounds = context.watch<TimerDraft>().timer.sounds;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        for (final moment in SoundMoment.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DropdownButtonFormField<String>(
              key: Key(moment.key),
              // Een onbekend geluid uit een bestand tonen we als geen geluid.
              initialValue:
                  _sounds.containsKey(sounds[moment]) ? sounds[moment] : '',
              decoration: InputDecoration(labelText: moment.label),
              items: [
                for (final MapEntry(:key, :value) in _sounds.entries)
                  DropdownMenuItem(value: key, child: Text(value)),
              ],
              onChanged: (sound) => _choose(moment, sound!),
            ),
          ),
      ],
    );
  }
}
