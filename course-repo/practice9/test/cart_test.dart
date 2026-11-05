import 'package:flutter_test/flutter_test.dart';
import 'package:shop/models/book.dart';
import 'package:shop/models/cart.dart';

void main() {
  group('Cart', () {
    test('adds unique books, tracks quantity and calculates total', () {
      final cart = Cart();
      var notifications = 0;
      cart.addListener(() => notifications++);

      expect(cart.add(books[0]), isTrue);
      expect(cart.add(books[1]), isTrue);
      expect(cart.add(books[0]), isFalse);
      expect(cart.count, 2);
      expect(cart.total, 7300);
      expect(cart.qtyOf(books[0]), 1);
      expect(notifications, 2);

      cart.increment(books[0]);
      expect(cart.qtyOf(books[0]), 2);
      expect(cart.count, 2);
      expect(cart.total, 11500);
      expect(notifications, 3);

      cart.remove(books[0]);
      expect(cart.items, [books[1]]);
      expect(cart.count, 1);
      expect(cart.total, 3100);
      expect(notifications, 4);

      cart.clear();
      expect(cart.items, isEmpty);
      expect(cart.total, 0);
      expect(notifications, 5);
    });

    test('exposes a read-only item list', () {
      final cart = Cart()..add(books.first);
      expect(() => cart.items.add(books[1]), throwsUnsupportedError);
    });
  });
}
