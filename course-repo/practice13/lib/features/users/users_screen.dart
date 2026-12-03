import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import 'users_model.dart';
import 'widgets/loading_view.dart';
import 'widgets/message_error_view.dart';
import 'widgets/offline_view.dart';
import 'widgets/server_error_view.dart';
import 'widgets/new_user_screen.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel?>()?.city;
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
      appBar: UsersHeader(onRefresh: model.loading ? null : model.load),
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
