import 'package:flutter/material.dart';

/// De knoppen van het startscherm, naast of onder elkaar.
class HomeActions extends StatelessWidget {
  final bool vertical;
  final VoidCallback onNew;
  final VoidCallback onImport;

  /// Leeg als er niets te exporteren valt.
  final VoidCallback? onExport;
  final VoidCallback onSettings;

  const HomeActions({
    super.key,
    required this.vertical,
    required this.onNew,
    required this.onImport,
    required this.onExport,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final buttons = [
      _button('new-timer', Icons.add_circle, 'Nieuw', onNew, color: primary),
      _button('import', Icons.download, 'Importeren', onImport),
      _button('export', Icons.upload, 'Exporteren', onExport),
      _button('settings', Icons.settings, 'Instellingen', onSettings),
    ];
    if (vertical) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: buttons,
      );
    }
    return Row(
      children: [for (final button in buttons) Expanded(child: button)],
    );
  }

  Widget _button(
      String key, IconData icon, String label, VoidCallback? onPressed,
      {Color? color}) {
    return TextButton(
      key: Key(key),
      onPressed: onPressed,
      style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: onPressed == null ? null : color),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
