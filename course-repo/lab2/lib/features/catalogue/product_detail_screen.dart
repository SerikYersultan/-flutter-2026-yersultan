import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/env.dart';
import '../../core/routes.dart';
import '../collection/collection_model.dart';
import '../collection/shopping_entry.dart';
import 'product.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.pushNamed<ShoppingEntry>(
      context,
      Routes.form,
      arguments: ShoppingEntry(
        id: 0,
        productId: product.id,
        productName: product.title,
        quantity: 1,
        date: DateTime.now(),
        status: EntryStatus.planned,
      ),
    );
    if (saved != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Added to my collection')));
    }
  }

  Future<void> _open(BuildContext context) async {
    bool opened;
    try {
      opened = await launchUrl(
        Uri.https(Env.host, '/products/${product.id}'),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select((CollectionModel model) => model.busy);
    final size = product.dimensions;
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(product.description),
          ListTile(title: const Text('ID'), subtitle: Text('${product.id}')),
          ListTile(
            title: const Text('Category'),
            subtitle: Text(product.category),
          ),
          if (product.brand case final brand?)
            ListTile(title: const Text('Brand'), subtitle: Text(brand)),
          ListTile(
            title: const Text('Price'),
            subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
          ),
          ListTile(
            title: const Text('Dimensions'),
            subtitle: Text('${size.width} × ${size.height} × ${size.depth} cm'),
          ),
          TextButton(
            onPressed: () => _open(context),
            child: const Text('Open in browser'),
          ),
          FilledButton(
            onPressed: busy ? null : () => _add(context),
            child: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Add to my collection'),
          ),
        ],
      ),
    );
  }
}
