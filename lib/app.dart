import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hiitbox/data/timer_list.dart';
import 'package:hiitbox/home/home_page.dart';
import 'package:hiitbox/settings/theme_settings.dart';
import 'package:provider/provider.dart';

class HiitboxApp extends StatelessWidget {
  final ThemeSettings theme;
  final TimerList timers;

  const HiitboxApp({super.key, required this.theme, required this.timers});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider.value(value: timers),
      ],
      child: Consumer<ThemeSettings>(
        builder: (context, theme, _) => MaterialApp(
          title: 'HIITbox',
          debugShowCheckedModeBanner: false,
          // Ook de teksten van Flutter zelf, zoals "Terug".
          locale: const Locale('nl'),
          supportedLocales: const [Locale('nl')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: theme.themeFor(Brightness.light),
          darkTheme: theme.themeFor(Brightness.dark),
          themeMode: theme.mode,
          home: const HomePage(),
        ),
      ),
    );
  }
}
