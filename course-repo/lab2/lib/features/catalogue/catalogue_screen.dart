import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/list_view_state.dart';
import 'catalogue_model.dart';
import 'product_list.dart';
import 'search_field.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue'),
        actions: [
          IconButton(
            tooltip: 'My collection',
            icon: const Icon(Icons.shopping_basket),
            onPressed: () => Navigator.pushNamed(context, Routes.collection),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            query: model.query,
            enabled: !model.loading,
            onSubmit: model.load,
          ),
          if (model.fromCache && model.error == null && !model.loading)
            MaterialBanner(
              content: const Text('Saved results · no connection'),
              actions: [
                TextButton(onPressed: model.load, child: const Text('Retry')),
              ],
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: model.load,
              child: ListViewState(
                loading: model.loading,
                error: model.error,
                empty: model.items.isEmpty,
                onRetry: model.load,
                onEmpty: () => model.load(''),
                emptyMessage: 'No products matched your search.',
                emptyLabel: 'Clear search',
                child: ProductList(items: model.items),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
