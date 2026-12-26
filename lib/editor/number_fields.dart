import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Een rij met een getal rechts. Een leeg veld telt als nul.
class CountRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final int value;
  final ValueChanged<int> onChanged;

  const CountRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: _DigitField(value: value, digits: 2, onChanged: onChanged),
      );
}

/// Een rij met een tijd rechts, in minuten en seconden of enkel in seconden.
class TimeRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final int seconds;
  final bool showMinutes;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const TimeRow({
    super.key,
    required this.icon,
    required this.title,
    required this.seconds,
    required this.showMinutes,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: enabled,
      leading: Icon(icon),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: showMinutes ? _minutesAndSeconds() : _onlySeconds(),
      ),
    );
  }

  List<Widget> _minutesAndSeconds() => [
        _field('m', seconds ~/ 60, 2,
            (minutes) => onChanged(minutes * 60 + seconds % 60)),
        // Tot 59, anders lopen de minuten mee op terwijl je typt.
        _field('s', seconds % 60, 2,
            (rest) => onChanged(seconds ~/ 60 * 60 + rest),
            max: 59),
      ];

  List<Widget> _onlySeconds() => [_field('s', seconds, 4, onChanged)];

  Widget _field(String unit, int value, int digits, ValueChanged<int> onChanged,
      {int? max}) {
    return _DigitField(
      // Een andere weergave is een ander veld, met een nieuwe beginwaarde.
      key: ValueKey('$unit$digits'),
      value: value,
      digits: digits,
      unit: unit,
      max: max,
      enabled: enabled,
      onChanged: onChanged,
    );
  }
}

/// Een klein veld voor enkel cijfers.
class _DigitField extends StatelessWidget {
  final int value;
  final int digits;
  final String unit;
  final int? max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const _DigitField({
    super.key,
    required this.value,
    required this.digits,
    required this.onChanged,
    this.unit = '',
    this.max,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24 + digits * 18,
      child: TextFormField(
        initialValue: value == 0 ? '' : '$value',
        enabled: enabled,
        textAlign: TextAlign.end,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        style: const TextStyle(fontSize: 26),
        decoration: InputDecoration(
          hintText: '0',
          suffixText: unit,
          border: InputBorder.none,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(digits),
          if (max case final max?) _MaxFormatter(max),
        ],
        onChanged: (text) => onChanged(int.tryParse(text) ?? 0),
      ),
    );
  }
}

/// Weigert een cijfer dat het getal te groot maakt.
class _MaxFormatter extends TextInputFormatter {
  final int max;

  _MaxFormatter(this.max);

  @override
  TextEditingValue formatEditUpdate(
          TextEditingValue oldValue, TextEditingValue newValue) =>
      (int.tryParse(newValue.text) ?? 0) > max ? oldValue : newValue;
}
