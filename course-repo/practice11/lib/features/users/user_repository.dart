import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';

class UserRepository {
  const UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    final response = await _api.get(Uri.https(_api.host, '/users'));
    _api.check(response);

    try {
      final json = _api.decode(response) as List<dynamic>;
      return json
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw BadResponseException('users: $error');
    }
  }

  Future<User> getById(int id) async {
    final response = await _api.get(Uri.https(_api.host, '/users/$id'));
    return _readUser(response, 'users/$id');
  }

  Future<User> create(User draft) async {
    final response = await _api.post(
      Uri.https(_api.host, '/users'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(draft.toJson()),
    );
    _api.check(response);

    if (response.statusCode != 201) {
      throw BadResponseException(
        'Expected HTTP 201, received ${response.statusCode}',
      );
    }

    return _readUser(response, 'users (created user)');
  }

  User _readUser(http.Response response, String path) {
    _api.check(response);
    try {
      final json = _api.decode(response) as Map<String, dynamic>;
      return User.fromJson(json);
    } on ApiException {
      rethrow;
    } catch (error) {
      throw BadResponseException('$path: $error');
    }
  }
}
