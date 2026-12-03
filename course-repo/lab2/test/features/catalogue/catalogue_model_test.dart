import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_planner/core/api/api_exception.dart';
import 'package:shopping_planner/features/catalogue/catalogue_model.dart';
import 'package:shopping_planner/features/catalogue/fake_catalogue_repository.dart';

void main() {
  test('the model sends the submitted query to its repository', () async {
    final model = CatalogueModel(FakeCatalogueRepository());
    addTearDown(model.dispose);
    await model.load('  mascara ');
    expect(model.query, 'mascara');
    expect(model.items.single.id, 1);
    expect(model.error, isNull);
    expect(model.loading, isFalse);
  });

  test('offline without cache leaves an explicit error', () async {
    final model = CatalogueModel(FakeCatalogueRepository(fail: true));
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test('late completion after disposing the model is safe', () async {
    final model = CatalogueModel(FakeCatalogueRepository());
    final pending = model.load();
    model.dispose();
    await pending;
  });
}
