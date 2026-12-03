import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'users_model.dart';
import 'widgets/error_views.dart';
import 'widgets/new_user_screen.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();

    final body = switch (model.error) {
      null =>
        model.loading && model.items.isEmpty
            ? const LoadingView()
            : RefreshIndicator(
                onRefresh: model.load,
                child: UserList(users: model.items),
              ),
      NoConnectionException() => OfflineView(onRetry: model.load),
      NotFoundException() || UnauthorizedException() => MessageErrorView(
        message: 'The requested data is unavailable.',
        onRetry: model.load,
      ),
      ServerException(:final status) => ServerErrorView(
        status: status,
        onRetry: model.load,
      ),
      BadResponseException() => const MessageErrorView(
        message: 'The server returned data that could not be read.',
      ),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('JSONPlaceholder users'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: model.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
          );
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New user'),
      ),
    );
  }
}
