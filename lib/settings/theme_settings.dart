import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Het gekozen thema en de accentkleur, bewaard op het toestel.
class ThemeSettings extends ChangeNotifier {
  static const _colorKey = 'seed_color';
  static const _modeKey = 'theme_mode';

  Color _color = Colors.deepPurple;
  ThemeMode _mode = ThemeMode.system;

  Color get color => _color;
  ThemeMode get mode => _mode;

  ThemeData themeFor(Brightness brightness) => ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: _color, brightness: brightness),
      );

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final color = preferences.getInt(_colorKey);
    final mode = preferences.getInt(_modeKey);
    if (color != null) _color = Color(color);
    if (mode != null) _mode = ThemeMode.values[mode];
    notifyListeners();
  }

  Future<void> setColor(Color color) async {
    _color = color;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_colorKey, color.toARGB32());
  }

  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_modeKey, mode.index);
  }
}
