import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shop/books_screen.dart';
import 'package:shop/cart_screen.dart';
import 'package:shop/main.dart';
import 'package:shop/models/book.dart';
import 'package:shop/models/cart.dart';

Widget appWithCart(Cart cart) =>
    ChangeNotifierProvider<Cart>.value(value: cart, child: const Shell());

void main() {
  testWidgets('provider lets both routes observe the same cart', (
    tester,
  ) async {
    final cart = Cart();
    await tester.pumpWidget(appWithCart(cart));
    await tester.pumpAndSettle();

    expect(find.byType(BooksScreen), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add').first);
    await tester.pump();

    expect(cart.items, [books.first]);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Added'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('×1'), findsOneWidget);
    expect(find.text('4200 ₸'), findsOneWidget);

    await tester.tap(find.byTooltip('Add one ${books.first.title}'));
    await tester.pumpAndSettle();
    expect(find.text('×2'), findsOneWidget);
    expect(find.text('8400 ₸'), findsOneWidget);

    await tester.tap(find.text('Clear cart'));
    await tester.pumpAndSettle();
    expect(find.text('Clear cart?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await tester.pumpAndSettle();
    expect(cart.items, isEmpty);
    expect(find.text('0 ₸'), findsOneWidget);
  });

  testWidgets('badge select ignores quantity-only notifications', (
    tester,
  ) async {
    final cart = Cart()..add(books.first);
    await tester.pumpWidget(appWithCart(cart));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open cart'));
    await tester.pumpAndSettle();

    final badgeBuilds = <String>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message == 'badge build') badgeBuilds.add(message!);
      originalDebugPrint(message, wrapWidth: wrapWidth);
    };

    try {
      final plus = find.byTooltip('Add one ${books.first.title}');
      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.tap(plus);
      await tester.pumpAndSettle();
      await tester.tap(plus);
      await tester.pumpAndSettle();

      expect(cart.qtyOf(books.first), 4);
      expect(badgeBuilds, isEmpty);

      await tester.tap(find.byTooltip('Remove ${books.first.title}'));
      await tester.pumpAndSettle();
      expect(cart.count, 0);
      expect(badgeBuilds, hasLength(1));
    } finally {
      debugPrint = originalDebugPrint;
    }
  });

  testWidgets('Add reports once and search filters books', (tester) async {
    final cart = Cart();
    await tester.pumpWidget(appWithCart(cart));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('book-search')),
      'Null Safety',
    );
    await tester.pumpAndSettle();
    expect(find.text('Null Safety for Humans'), findsOneWidget);
    expect(find.text('Widgets All the Way Down'), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Add'));
    await tester.pump();
    expect(find.text('Added'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
