import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'product.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repository, {this.query = ''});

  final CatalogueRepository _repository;
  String query;
  List<Product> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;
  bool _disposed = false;

  Future<void> load([String? search]) async {
    if (loading || _disposed) return;
    query = search?.trim() ?? query;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.getAll(query);
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
