import 'package:material_ui/material_ui.dart';

import 'error_scaffold.dart';

class ServerErrorView extends StatelessWidget {
  const ServerErrorView({
    super.key,
    required this.status,
    required this.onRetry,
  });

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorScaffold(
      icon: Icons.cloud_queue,
      title: 'Server error ($status)',
      message: 'The server could not complete the request.',
      onRetry: onRetry,
    );
  }
}
