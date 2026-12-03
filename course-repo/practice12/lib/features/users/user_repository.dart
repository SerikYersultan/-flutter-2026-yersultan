import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';
import 'users_result.dart';

class UserRepository {
  const UserRepository(this._api, {this._cache = const UsersCache()});

  final ApiClient _api;
  final UsersCache _cache;

  Future<UsersResult> getAll() async {
    try {
      final response = await _api.get(Uri.https(_api.host, '/users'));
      final users = _parse('users', () {
        final json = _api.decode(response) as List<dynamic>;
        return [
          for (final item in json) User.fromJson(item as Map<String, dynamic>),
        ];
      });
      try {
        await _cache.save(users);
      } on FileSystemException catch (error) {
        log('Could not write users cache', error: error, name: 'users');
      }
      return (items: users, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<User> getById(int id) async {
    final response = await _api.get(Uri.https(_api.host, '/users/$id'));
    return _decodeUser(response, 'users/$id');
  }

  Future<User> create(User draft) async {
    final response = await _api.post(
      Uri.https(_api.host, '/users'),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(draft.toJson()),
    );
    if (response.statusCode != 201) {
      throw BadResponseException(
        'Expected HTTP 201, received ${response.statusCode}',
      );
    }
    return _decodeUser(response, 'users (created user)');
  }

  User _decodeUser(http.Response response, String resource) => _parse(
    resource,
    () => User.fromJson(_api.decode(response) as Map<String, dynamic>),
  );

  T _parse<T>(String resource, T Function() parse) {
    try {
      return parse();
    } on FormatException catch (error) {
      throw BadResponseException('$resource: ${error.message}');
    } on TypeError catch (error, trace) {
      log(resource, error: error, stackTrace: trace, name: 'users');
      throw BadResponseException('$resource: invalid JSON object');
    }
  }
}
