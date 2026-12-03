import 'package:material_ui/material_ui.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading users…'),
        ],
      ),
    );
  }
}

class MessageErrorView extends StatelessWidget {
  const MessageErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return _ErrorScaffold(
      icon: Icons.error_outline,
      title: 'Could not load users',
      message: message,
      onRetry: onRetry,
    );
  }
}

class OfflineView extends StatelessWidget {
  const OfflineView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ErrorScaffold(
      icon: Icons.cloud_off,
      title: 'No connection',
      message: 'Check your connection and try again.',
      onRetry: onRetry,
    );
  }
}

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
    return _ErrorScaffold(
      icon: Icons.cloud_queue,
      title: 'Server error ($status)',
      message: 'The server could not complete the request.',
      onRetry: onRetry,
    );
  }
}

class _ErrorScaffold extends StatelessWidget {
  const _ErrorScaffold({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colorScheme.error),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (onRetry case final retry?) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
