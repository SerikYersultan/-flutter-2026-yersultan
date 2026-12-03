import 'package:material_ui/material_ui.dart';

import '../../settings/settings_screen.dart';

class UsersHeader extends StatelessWidget implements PreferredSizeWidget {
  const UsersHeader({super.key, required this.onRefresh});

  final VoidCallback? onRefresh;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('JSONPlaceholder users'),
      actions: [
        IconButton(
          tooltip: 'Refresh',
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
          icon: const Icon(Icons.settings),
        ),
      ],
    );
  }
}
