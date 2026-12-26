import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hiitbox/app.dart';
import 'package:hiitbox/data/timer_list.dart';
import 'package:hiitbox/data/timer_store.dart';
import 'package:hiitbox/settings/theme_settings.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(_ownLicenses);
  await _askForExactAlarms();

  final theme = ThemeSettings();
  await theme.load();
  runApp(HiitboxApp(theme: theme, timers: TimerList(TimerStore())));
}

/// Nodig om de teller stipt te laten lopen als het scherm uit staat.
Future<void> _askForExactAlarms() async {
  if (await Permission.scheduleExactAlarm.isDenied) {
    // Niet afwachten: Android opent hiervoor een eigen scherm.
    Permission.scheduleExactAlarm.request();
  }
}

Stream<LicenseEntry> _ownLicenses() async* {
  yield LicenseEntryWithLineBreaks(
      ['HIITbox', 'OpenHIIT'], await rootBundle.loadString('LICENSE'));
  yield LicenseEntryWithLineBreaks(
      ['DM Mono'], await rootBundle.loadString('google_fonts/OFL.txt'));
}
