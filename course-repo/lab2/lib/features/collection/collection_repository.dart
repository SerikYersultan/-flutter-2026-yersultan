import 'shopping_entry.dart';

abstract interface class CollectionRepository {
  Future<List<ShoppingEntry>> getAll();
  Future<ShoppingEntry> getById(int id);
  Future<ShoppingEntry> create(ShoppingEntry draft);
  Future<ShoppingEntry> update(ShoppingEntry entry);
  Future<void> delete(int id);
}
