import 'package:flutter/material.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off, size: 48),
        const SizedBox(height: 12),
        const Text('Could not load students'),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('retry'),
          onPressed: onRetry,
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}
