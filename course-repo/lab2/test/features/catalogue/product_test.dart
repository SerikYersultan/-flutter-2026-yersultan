import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_planner/features/catalogue/dimensions.dart';
import 'package:shopping_planner/features/catalogue/fake_catalogue_repository.dart';
import 'package:shopping_planner/features/catalogue/product.dart';

void main() {
  test('round-trips a product with nested dimensions and nullable brand', () {
    final original = FakeCatalogueRepository.products.last.toJson();
    final decoded = Product.fromJson(original);
    expect(decoded.toJson(), original);
    expect(decoded.brand, isNull);
  });

  test('integer and double dimensions decode as doubles', () {
    final dimensions = Dimensions.fromJson({
      'width': 12,
      'height': 12.4,
      'depth': 30,
    });
    expect(dimensions.width, 12.0);
    expect(dimensions.toJson(), {'width': 12.0, 'height': 12.4, 'depth': 30.0});
  });

  test('invalid nested dimensions identify the field', () {
    final original = FakeCatalogueRepository.products.first.toJson();
    expect(
      () => Product.fromJson({
        ...original,
        'dimensions': {'width': '12'},
      }),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('dimensions.width'),
        ),
      ),
    );
  });

  test('a product price cannot be a string', () {
    final original = FakeCatalogueRepository.products.first.toJson();
    expect(
      () => Product.fromJson({...original, 'price': '12'}),
      throwsFormatException,
    );
  });
}
