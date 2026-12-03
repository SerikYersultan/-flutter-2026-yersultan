import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'collection_repository.dart';
import 'shopping_entry.dart';

class CollectionModel extends ChangeNotifier {
  CollectionModel(this._repository);

  final CollectionRepository _repository;
  List<ShoppingEntry> items = const [];
  ApiException? error;
  bool busy = false;
  bool _disposed = false;

  int get plannedCount => items.where((entry) => entry.isPlanned).length;

  Future<void> load() async {
    if (busy || _disposed) return;
    _start();
    try {
      items = await _repository.getAll();
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      _finish();
    }
  }

  Future<ShoppingEntry?> save(ShoppingEntry entry) async {
    if (busy || _disposed) return null;
    _start();
    try {
      if (entry.id == 0) {
        final saved = await _repository.create(entry);
        items = [...items, saved];
        return saved;
      }
      final saved = await _repository.update(entry);
      items = [
        for (final item in items)
          if (item.id == saved.id) saved else item,
      ];
      return saved;
    } finally {
      _finish();
    }
  }

  Future<void> delete(int id) async {
    if (busy || _disposed) return;
    _start();
    try {
      await _repository.delete(id);
      items = items.where((entry) => entry.id != id).toList();
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      _finish();
    }
  }

  void _start() {
    busy = true;
    error = null;
    notifyListeners();
  }

  void _finish() {
    busy = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
