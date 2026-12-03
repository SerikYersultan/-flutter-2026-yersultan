import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_planner/features/collection/shopping_entry.dart';

const entryJson = <String, dynamic>{
  'id': 1,
  'productId': 2,
  'productName': 'Eyeshadow Palette with Mirror',
  'quantity': 2,
  'date': '2026-11-24',
  'status': 'planned',
  'note': null,
};

void main() {
  test('round-trips the date, status and nullable note', () {
    final entry = ShoppingEntry.fromJson(entryJson);
    expect(entry.date, DateTime(2026, 11, 24));
    expect(entry.toJson(), entryJson);
  });

  test('invalid quantity names the JSON field', () {
    expect(
      () => ShoppingEntry.fromJson({...entryJson, 'quantity': 'two'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('quantity'),
        ),
      ),
    );
  });
}
