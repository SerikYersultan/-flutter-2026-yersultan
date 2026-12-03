import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';
import 'users_result.dart';

class HttpUserRepository implements UserRepository {
  const HttpUserRepository(this._api, {this._cache = const UsersCache()});

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final response = await _api.get(Uri.https(_api.host, '/users'));
      final users = _parse('users', () {
        final json = _api.decode(response) as List<dynamic>;
        return [for (final item in json) _readUser(item, 'users')];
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

  @override
  Future<User> getById(int id) async {
    final response = await _api.get(Uri.https(_api.host, '/users/$id'));
    return _parse(
      'users/$id',
      () => _readUser(_api.decode(response), 'users/$id'),
    );
  }

  @override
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
    return _parse(
      'users (created user)',
      () => _readUser(_api.decode(response), 'users (created user)'),
    );
  }

  User _readUser(Object? data, String resource) {
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError {
      // JSONPlaceholder sends both coordinates as strings.
      if (data case {'address': {'geo': final Map<String, dynamic> geo}}) {
        for (final field in ['lat', 'lng']) {
          if (geo[field] is! String) {
            final message = '$resource: address.geo.$field is not a String';
            log(message, name: 'users');
            throw BadResponseException(message);
          }
        }
      }
      rethrow;
    }
  }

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
