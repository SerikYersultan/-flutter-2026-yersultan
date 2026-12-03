import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;
  bool _disposed = false;

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  List<User> inCity(String? city) => city == null
      ? items
      : items.where((user) => user.address.city == city).toList();

  Future<void> load() async {
    if (loading || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<User> create(User draft) async {
    final user = await _repo.create(draft);
    if (!_disposed) {
      items = [user, ...items];
      notifyListeners();
    }
    return user;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
