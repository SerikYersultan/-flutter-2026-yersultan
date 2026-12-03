import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/list_view_state.dart';
import 'collection_model.dart';
import 'planned_count.dart';
import 'shopping_entry.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  Future<void> _delete(BuildContext context, ShoppingEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text(entry.productName),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<CollectionModel>().delete(entry.id);
    }
  }

  Future<void> _edit(BuildContext context, ShoppingEntry entry) async {
    final saved = await Navigator.pushNamed<ShoppingEntry>(
      context,
      Routes.form,
      arguments: entry,
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Changes saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CollectionModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My collection'),
        actions: const [PlannedCount()],
      ),
      body: RefreshIndicator(
        onRefresh: model.load,
        child: ListViewState(
          loading: model.busy,
          error: model.error,
          empty: model.items.isEmpty,
          onRetry: model.load,
          onEmpty: () => Navigator.pop(context),
          emptyMessage:
              'Add a product from the catalogue to plan your shopping.',
          emptyLabel: 'Open catalogue',
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: model.items.length,
            itemBuilder: (context, index) {
              final entry = model.items[index];
              final date = MaterialLocalizations.of(context)
                  .formatCompactDate(entry.date);
              return ListTile(
                title: Text(entry.productName),
                subtitle: Text(
                  '${entry.status.name} · ${entry.quantity} · $date',
                ),
                onTap: () => _edit(context, entry),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) => action == 'edit'
                      ? _edit(context, entry)
                      : _delete(context, entry),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
