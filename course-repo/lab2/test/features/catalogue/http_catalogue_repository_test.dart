import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shopping_planner/core/api/api_client.dart';
import 'package:shopping_planner/core/api/api_exception.dart';
import 'package:shopping_planner/features/catalogue/catalogue_cache.dart';
import 'package:shopping_planner/features/catalogue/fake_catalogue_repository.dart';
import 'package:shopping_planner/features/catalogue/http_catalogue_repository.dart';

void main() {
  test(
    'search uses the server query and falls back to the last saved results',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'shopping-catalogue-',
      );
      addTearDown(() => directory.delete(recursive: true));
      var offline = true;
      final api = ApiClient(
        MockClient((request) async {
          if (offline) throw const SocketException('offline');
          expect(request.url.path, '/products/search');
          expect(request.url.queryParameters['q'], 'mascara & brush');
          return http.Response(
            jsonEncode({
              'products': [FakeCatalogueRepository.products.first.toJson()],
            }),
            200,
          );
        }),
      );
      addTearDown(api.close);
      final repository = HttpCatalogueRepository(
        api,
        CatalogueCache(directory: () async => directory),
      );
      await expectLater(
        repository.getAll('mascara & brush'),
        throwsA(isA<NoConnectionException>()),
      );
      offline = false;
      expect((await repository.getAll('mascara & brush')).fromCache, isFalse);
      offline = true;
      final cached = await repository.getAll('');
      expect(cached.fromCache, isTrue);
      expect(cached.items.single.id, 1);
      offline = false;
      expect((await repository.getAll('mascara & brush')).fromCache, isFalse);
    },
  );
}
