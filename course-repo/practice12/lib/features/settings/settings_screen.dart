import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../profile/profile_screen.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = {
      ?settings.city,
      for (final user in context.watch<UsersModel>().items)
        if (user.address.city.isNotEmpty) user.address.city,
    }.toList()..sort();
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
          DropdownButtonFormField<String>(
            initialValue: settings.city ?? '',
            decoration: const InputDecoration(labelText: 'City filter'),
            items: [
              const DropdownMenuItem(value: '', child: Text('All cities')),
              for (final city in cities)
                DropdownMenuItem(value: city, child: Text(city)),
            ],
            onChanged: (city) =>
                context.read<SettingsModel>().setCity(city == '' ? null : city),
          ),
          ListTile(
            title: const Text('Profile'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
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
