import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hiitbox/app.dart';
import 'package:hiitbox/data/timer_list.dart';
import 'package:hiitbox/data/timer_store.dart';
import 'package:hiitbox/settings/theme_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(_ownLicenses);

  final theme = ThemeSettings();
  await theme.load();
  runApp(HiitboxApp(theme: theme, timers: TimerList(TimerStore())));
}

Stream<LicenseEntry> _ownLicenses() async* {
  yield LicenseEntryWithLineBreaks(
      ['HIITbox', 'OpenHIIT'], await rootBundle.loadString('LICENSE'));
  yield LicenseEntryWithLineBreaks(
      ['DM Mono'], await rootBundle.loadString('google_fonts/OFL.txt'));
}
