import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    const mode = kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug';
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          FutureBuilder(
            future: _info,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const ListTile(title: Text('Version unavailable'));
              }
              final info = snapshot.data;
              if (info == null) return const LinearProgressIndicator();
              return ListTile(
                title: Text('Version ${info.version} (${info.buildNumber})'),
              );
            },
          ),
          const ListTile(title: Text('Mode: $mode')),
          const ListTile(title: Text('Environment: ${Env.name}')),
          const ListTile(title: Text('Catalogue host: ${Env.host}')),
          const ListTile(title: Text('Collection host: ${Env.collectionHost}')),
          ListTile(
            title: const Text('Licences'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Shopping Planner',
            ),
          ),
        ],
      ),
    );
  }
}
