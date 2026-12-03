import 'package:material_ui/material_ui.dart';

import '../user.dart';
import '../user_detail_screen.dart';

class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Text(user.name.characters.firstOrNull ?? '?'),
      ),
      title: Text(user.name),
      subtitle: Text('${user.email}\n${user.address.city}'),
      isThreeLine: true,
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => UserDetailScreen(user: user)),
      ),
    );
  }
}
