import '../../core/api/api_exception.dart';
import 'collection_repository.dart';
import 'shopping_entry.dart';

class FakeCollectionRepository implements CollectionRepository {
  FakeCollectionRepository({this.fail = false});

  bool fail;
  var _nextId = 2;
  final _entries = [
    ShoppingEntry(
      id: 1,
      productId: 1,
      productName: 'Essence Mascara Lash Princess',
      quantity: 1,
      date: DateTime(2026, 11, 24),
      status: EntryStatus.planned,
    ),
  ];

  void _check() {
    if (fail) throw const NoConnectionException();
  }

  int _index(int id) {
    _check();
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) throw const NotFoundException();
    return index;
  }

  @override
  Future<List<ShoppingEntry>> getAll() async {
    _check();
    return List.unmodifiable(_entries);
  }

  @override
  Future<ShoppingEntry> getById(int id) async => _entries[_index(id)];

  @override
  Future<ShoppingEntry> create(ShoppingEntry draft) async {
    _check();
    final saved = draft.copyWith(id: _nextId++);
    _entries.add(saved);
    return saved;
  }

  @override
  Future<ShoppingEntry> update(ShoppingEntry entry) async =>
      _entries[_index(entry.id)] = entry;

  @override
  Future<void> delete(int id) async {
    _entries.removeAt(_index(id));
  }
}
