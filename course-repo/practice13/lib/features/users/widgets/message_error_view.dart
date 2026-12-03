import 'package:material_ui/material_ui.dart';

import 'error_scaffold.dart';

class MessageErrorView extends StatelessWidget {
  const MessageErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorScaffold(
      icon: Icons.error_outline,
      title: 'Could not load users',
      message: message,
      onRetry: onRetry,
    );
  }
}
