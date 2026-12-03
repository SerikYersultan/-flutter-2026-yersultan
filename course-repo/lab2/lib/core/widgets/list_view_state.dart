import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import '../api/error_message.dart';

class ListViewState extends StatelessWidget {
  const ListViewState({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.onRetry,
    required this.onEmpty,
    required this.emptyMessage,
    required this.emptyLabel,
    required this.child,
  });

  final bool loading;
  final ApiException? error;
  final bool empty;
  final VoidCallback onRetry;
  final VoidCallback onEmpty;
  final String emptyMessage;
  final String emptyLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final failure = error;
    if (failure == null && !empty) return child;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 64),
        Text(
          failure == null ? emptyMessage : apiMessage(failure),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(
            onPressed: failure == null ? onEmpty : onRetry,
            child: Text(failure == null ? emptyLabel : 'Retry'),
          ),
        ),
      ],
    );
  }
}
