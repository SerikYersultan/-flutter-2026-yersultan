import 'package:material_ui/material_ui.dart';

import '../../core/routes.dart';
import 'product.dart';

class ProductList extends StatelessWidget {
  const ProductList({super.key, required this.items});

  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 72 + MediaQuery.textScalerOf(context).scale(44),
            ),
            itemCount: items.length,
            itemBuilder: _tile,
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: _tile,
        );
      },
    );
  }

  Widget _tile(BuildContext context, int index) {
    final product = items[index];
    return Card(
      child: ListTile(
        title: Text(
          product.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
        onTap: () =>
            Navigator.pushNamed(context, Routes.detail, arguments: product),
      ),
    );
  }
}
