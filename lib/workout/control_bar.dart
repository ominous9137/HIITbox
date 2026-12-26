import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// De knoppen onder de teller. De volumeknop zet er een schuif voor in de
/// plaats.
class ControlBar extends StatefulWidget {
  final bool paused;
  final VoidCallback onPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onRestart;

  const ControlBar({
    super.key,
    required this.paused,
    required this.onPause,
    required this.onNext,
    required this.onPrevious,
    required this.onRestart,
  });

  @override
  State<ControlBar> createState() => _ControlBarState();
}

class _ControlBarState extends State<ControlBar> {
  /// De dienst op de achtergrond leest deze waarde, van 0 tot 100.
  static const _volumeKey = 'volume';

  double _volume = 80;
  bool _showVolume = false;

  @override
  void initState() {
    super.initState();
    _loadVolume();
  }

  Future<void> _loadVolume() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _volume = preferences.getDouble(_volumeKey) ?? _volume);
  }

  Future<void> _saveVolume(double volume) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_volumeKey, volume);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black26,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _button('volume', _showVolume ? Icons.close : Icons.volume_up,
              'Volume', () => setState(() => _showVolume = !_showVolume)),
          if (_showVolume) Expanded(child: _slider()) else ..._controls(),
        ],
      ),
    );
  }

  List<Widget> _controls() => [
        _button('previous', Icons.skip_previous, 'Vorige', widget.onPrevious),
        _button(
          'pause',
          widget.paused ? Icons.play_arrow : Icons.pause,
          widget.paused ? 'Verder' : 'Pauzeren',
          widget.onPause,
          size: 48,
        ),
        _button('next', Icons.skip_next, 'Volgende', widget.onNext),
        _button('restart', Icons.restart_alt, 'Opnieuw', widget.onRestart),
      ];

  Widget _slider() => Slider(
        value: _volume,
        max: 100,
        activeColor: Colors.white,
        onChanged: (volume) => setState(() => _volume = volume),
        onChangeEnd: _saveVolume,
      );

  Widget _button(
          String key, IconData icon, String tooltip, VoidCallback onPressed,
          {double size = 32}) =>
      IconButton(
        key: Key(key),
        tooltip: tooltip,
        color: Colors.white,
        iconSize: size,
        icon: Icon(icon),
        onPressed: onPressed,
      );
}
