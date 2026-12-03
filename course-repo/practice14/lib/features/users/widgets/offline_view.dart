import 'package:material_ui/material_ui.dart';

import 'error_scaffold.dart';

class OfflineView extends StatelessWidget {
  const OfflineView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorScaffold(
      icon: Icons.cloud_off,
      title: 'No connection',
      message: 'Check your connection and try again.',
      onRetry: onRetry,
    );
  }
}
