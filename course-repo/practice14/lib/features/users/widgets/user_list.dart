import 'package:material_ui/material_ui.dart';

import '../user.dart';
import 'empty_users_view.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  const UserList({super.key, required this.users});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return const EmptyUsersView();
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, index) => UserTile(user: users[index]),
    );
  }
}
