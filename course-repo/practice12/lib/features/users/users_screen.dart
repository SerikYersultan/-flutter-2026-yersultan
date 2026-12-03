import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'users_model.dart';
import 'widgets/error_views.dart';
import 'widgets/new_user_screen.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
    final body = switch (model.error) {
      null =>
        model.loading && !model.fromCache && model.items.isEmpty
            ? const LoadingView()
            : Column(
                children: [
                  if (model.fromCache)
                    OfflineBanner(onRetry: model.loading ? null : model.load),
                  if (model.loading) const LinearProgressIndicator(),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: model.load,
                      child: UserList(users: model.inCity(city)),
                    ),
                  ),
                ],
              ),
      NoConnectionException() => OfflineView(onRetry: model.load),
      NotFoundException() => MessageErrorView(
        message: 'The requested data is unavailable.',
        onRetry: model.load,
      ),
      UnauthorizedException() => const MessageErrorView(
        message: 'The server rejected the session.',
      ),
      ServerException(:final status) => ServerErrorView(
        status: status,
        onRetry: model.load,
      ),
      ClientException(:final status) => MessageErrorView(
        message: 'Request failed ($status).',
        onRetry: model.load,
      ),
      BadResponseException() => MessageErrorView(
        message: 'The server returned data that could not be read.',
        onRetry: model.load,
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('JSONPlaceholder users'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: model.loading ? null : model.load,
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
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
        ),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New user'),
      ),
    );
  }
}
