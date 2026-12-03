import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_planner/core/api/api_exception.dart';
import 'package:shopping_planner/features/collection/collection_model.dart';
import 'package:shopping_planner/features/collection/fake_collection_repository.dart';
import 'package:shopping_planner/features/collection/shopping_entry.dart';

void main() {
  test(
    'counts only planned entries and applies returned CRUD results',
    () async {
      final model = CollectionModel(FakeCollectionRepository());
      addTearDown(model.dispose);
      await model.load();
      expect(model.plannedCount, 1);
      final entry = model.items.single;
      final created = await model.save(entry.copyWith(id: 0));
      expect(created?.id, 2);
      expect(model.plannedCount, 2);
      await model.save(entry.copyWith(status: EntryStatus.bought));
      expect(model.plannedCount, 1);
      await model.delete(2);
      expect(model.plannedCount, 0);
    },
  );

  test('offline collection exposes the error and stops loading', () async {
    final model = CollectionModel(FakeCollectionRepository(fail: true));
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.busy, isFalse);
  });
}
