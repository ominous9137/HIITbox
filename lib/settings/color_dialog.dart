import 'package:flutter/material.dart';
import 'package:flutter_material_color_picker/flutter_material_color_picker.dart';

/// Laat een kleur kiezen. Geeft niets terug als je annuleert.
Future<Color?> pickColor(BuildContext context, Color current) {
  return showDialog<Color>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Kies een kleur'),
      content: MaterialColorPicker(
        allowShades: false,
        selectedColor: current,
        onMainColorChange: (color) => Navigator.pop(context, color),
      ),
    ),
  );
}

/// Het bolletje dat de gekozen kleur toont.
class ColorDot extends StatelessWidget {
  final Color color;

  const ColorDot(this.color, {super.key});

  @override
  Widget build(BuildContext context) =>
      CircleAvatar(radius: 12, backgroundColor: color);
}
