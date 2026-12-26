import 'package:flutter/material.dart';
import 'package:hiitbox/settings/color_dialog.dart';
import 'package:hiitbox/settings/theme_settings.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

const _modeLabels = {
  ThemeMode.system: 'Zoals het toestel',
  ThemeMode.light: 'Licht',
  ThemeMode.dark: 'Donker',
};

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeSettings>();
    return Scaffold(
      appBar: AppBar(title: const Text('Instellingen')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Thema'),
            trailing: _modeMenu(theme),
          ),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('Accentkleur'),
            trailing: ColorDot(theme.color),
            onTap: () async {
              final color = await pickColor(context, theme.color);
              if (color != null) await theme.setColor(color);
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('Privacy'),
            subtitle: Text('HIITbox heeft geen internettoegang. '
                'Je timers blijven op je toestel.'),
          ),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: const Text('Licenties'),
            subtitle: const Text('Gebaseerd op OpenHIIT'),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'HIITbox'),
          ),
          const _VersionTile(),
        ],
      ),
    );
  }

  Widget _modeMenu(ThemeSettings theme) => DropdownButton<ThemeMode>(
        value: theme.mode,
        underline: const SizedBox(),
        onChanged: (mode) => theme.setMode(mode!),
        items: [
          for (final MapEntry(:key, :value) in _modeLabels.entries)
            DropdownMenuItem(value: key, child: Text(value)),
        ],
      );
}

class _VersionTile extends StatefulWidget {
  const _VersionTile();

  @override
  State<_VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends State<_VersionTile> {
  final _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => ListTile(
        leading: const Icon(Icons.info_outline),
        title: const Text('Versie'),
        trailing: FutureBuilder(
          future: _info,
          builder: (context, snapshot) => Text(snapshot.data?.version ?? ''),
        ),
      );
}
