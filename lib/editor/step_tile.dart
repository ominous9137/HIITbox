import 'package:flutter/material.dart';
import 'package:hiitbox/format.dart';
import 'package:hiitbox/models/workout_step.dart';

/// Eén stap in de lijst van de workout, met een naamveld bij een oefening.
class StepTile extends StatelessWidget {
  final WorkoutStep step;
  final bool showMinutes;

  /// Leeg bij een stap die je geen naam kunt geven.
  final ValueChanged<String>? onNamed;

  const StepTile({
    super.key,
    required this.step,
    required this.showMinutes,
    required this.onNamed,
  });

  static const _style = TextStyle(fontSize: 22, color: Colors.white);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: step.kind.color.withAlpha(200),
      margin: const EdgeInsets.all(5),
      child: ListTile(
        leading: SizedBox(
          width: 32,
          child: onNamed == null
              ? null
              : Text('${step.index + 1}',
                  style: _style.copyWith(fontWeight: FontWeight.bold)),
        ),
        title: onNamed == null
            ? Text(step.kind.label, style: _style)
            : _nameField(),
        trailing: Text(formatDuration(step.seconds, showMinutes: showMinutes),
            style: _style),
      ),
    );
  }

  Widget _nameField() => TextFormField(
        key: Key('${step.kind.name}-${step.round}-${step.index}'),
        initialValue: step.name,
        onChanged: onNamed,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        style: _style.copyWith(fontSize: 20),
        cursorColor: Colors.white,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: Colors.black26,
          hintText: step.kind.label,
          hintStyle: _style.copyWith(fontSize: 20, color: Colors.white60),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      );
}
