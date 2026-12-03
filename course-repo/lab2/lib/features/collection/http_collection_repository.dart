import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'collection_repository.dart';
import 'shopping_entry.dart';

class HttpCollectionRepository implements CollectionRepository {
  const HttpCollectionRepository(
    this._api, {
    this.localHttp = false,
    this.resourcePath = '/entries',
  });

  final ApiClient _api;
  final bool localHttp;
  final String resourcePath;
  static const _headers = {'Content-Type': 'application/json'};

  Uri _uri([int? id]) {
    if (_api.host.isEmpty) {
      throw const BadResponseException('COLLECTION_HOST is not configured');
    }
    final path = id == null ? resourcePath : '$resourcePath/$id';
    return localHttp ? Uri.http(_api.host, path) : Uri.https(_api.host, path);
  }

  ShoppingEntry _item(Object? json) =>
      ShoppingEntry.fromJson(json as Map<String, dynamic>);

  T _parse<T>(http.Response response, T Function(Object?) read) {
    try {
      return read(_api.decode(response));
    } on TypeError catch (error, trace) {
      if (kDebugMode) {
        log(
          'Invalid field in entries',
          error: error,
          stackTrace: trace,
          name: 'collection',
        );
      }
      throw BadResponseException('entries: $error');
    } on FormatException catch (error) {
      if (kDebugMode) log(error.message, name: 'collection');
      throw BadResponseException('entries: ${error.message}');
    }
  }

  @override
  Future<List<ShoppingEntry>> getAll() async => _parse(
    await _api.get(_uri()),
    (json) => (json as List<dynamic>).map(_item).toList(),
  );

  @override
  Future<ShoppingEntry> getById(int id) async =>
      _parse(await _api.get(_uri(id)), _item);

  @override
  Future<ShoppingEntry> create(ShoppingEntry draft) async {
    final json = draft.toJson()..remove('id');
    final response = await _api.post(
      _uri(),
      headers: _headers,
      body: jsonEncode(json),
    );
    if (response.statusCode != 201) {
      throw BadResponseException(
        'POST entries: expected 201, got ${response.statusCode}',
      );
    }
    return _parse(response, _item);
  }

  @override
  Future<ShoppingEntry> update(ShoppingEntry entry) async => _parse(
    await _api.put(
      _uri(entry.id),
      headers: _headers,
      body: jsonEncode(entry.toJson()),
    ),
    _item,
  );

  @override
  Future<void> delete(int id) async {
    final response = await _api.delete(_uri(id));
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw BadResponseException(
        'DELETE entries: expected 204 or 200, got ${response.statusCode}',
      );
    }
  }
}
