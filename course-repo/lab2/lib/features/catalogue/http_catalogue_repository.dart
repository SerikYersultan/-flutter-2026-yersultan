import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'catalogue_cache.dart';
import 'catalogue_repository.dart';
import 'product.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  const HttpCatalogueRepository(this._api, this._cache);

  final ApiClient _api;
  final CatalogueCache _cache;

  @override
  Future<CatalogueResult> getAll(String query) async {
    try {
      final response = await _api.get(
        Uri.https(_api.host, query.isEmpty ? '/products' : '/products/search', {
          'limit': '30',
          if (query.isNotEmpty) 'q': query,
        }),
      );
      final result = _api.decode(response);
      final items = _parse(result);
      await _cache.save(items);
      return (items: items, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  List<Product> _parse(Object? payload) {
    try {
      final list =
          (payload as Map<String, dynamic>)['products'] as List<dynamic>;
      return [
        for (final item in list) Product.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException catch (error) {
      if (kDebugMode) log(error.message, name: 'catalogue');
      throw BadResponseException('products: ${error.message}');
    } on TypeError catch (error) {
      if (kDebugMode) {
        log('Invalid products list', error: error, name: 'catalogue');
      }
      throw const BadResponseException(
        'products: expected an array of objects',
      );
    }
  }
}
