import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/cart.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _clearAfterConfirmation(BuildContext context) async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('Remove every book from your cart?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (context.mounted && clear == true) {
      context.read<Cart>().clear();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Cart'),
      actions: [
        TextButton(
          onPressed: () => _clearAfterConfirmation(context),
          child: const Text('Clear cart'),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: Consumer<Cart>(
            builder: (context, cart, _) => ListView(
              children: [
                for (final book in cart.items)
                  ListTile(
                    key: ValueKey(book.title),
                    title: Text(book.title),
                    subtitle: Text('${book.author} · ${book.price} ₸ each'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('×${cart.qtyOf(book)}'),
                        IconButton(
                          tooltip: 'Add one ${book.title}',
                          onPressed: () => cart.increment(book),
                          icon: const Icon(Icons.add),
                        ),
                        IconButton(
                          tooltip: 'Remove ${book.title}',
                          onPressed: () => cart.remove(book),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Consumer<Cart>(
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long),
              SizedBox(width: 8),
              Text('Total'),
            ],
          ),
          builder: (context, cart, child) => Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                child!,
                const SizedBox(width: 8),
                Text('${cart.total} ₸'),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
