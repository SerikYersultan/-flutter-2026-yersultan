import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/env.dart';
import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import 'about_screen.dart';
import 'widgets/city_filter.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _setHost(BuildContext context) async {
    final settings = context.read<SettingsModel>();
    final host = await showDialog<String>(
      context: context,
      builder: (_) => HostDialog(host: settings.host),
    );
    if (host != null && context.mounted) await settings.setHost(host);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) => context.read<SettingsModel>().setDark(value),
          ),
          const CityFilter(),
          ListTile(
            title: const Text('Profile'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          if (kDebugMode)
            ListTile(
              title: const Text('Developer: API host'),
              subtitle: Text(settings.host),
              onTap: () => _setHost(context),
            ),
          ListTile(
            title: const Text('Sign out'),
            onTap: () => context.read<AuthModel>().logout(),
          ),
        ],
      ),
    );
  }
}

class HostDialog extends StatefulWidget {
  const HostDialog({super.key, required this.host});

  final String host;

  @override
  State<HostDialog> createState() => _HostDialogState();
}

class _HostDialogState extends State<HostDialog> {
  late final _controller = TextEditingController(text: widget.host);
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API host'),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _controller,
          decoration: const InputDecoration(hintText: Env.host),
          validator: (value) {
            final host = value?.trim() ?? '';
            final uri = Uri.tryParse('https://$host');
            return uri != null &&
                    uri.host.isNotEmpty &&
                    uri.userInfo.isEmpty &&
                    !uri.hasQuery &&
                    !uri.hasFragment &&
                    uri.path.isEmpty
                ? null
                : 'Enter a host, optionally with a port.';
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState?.validate() ?? false) {
              Navigator.pop(context, _controller.text.trim());
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
