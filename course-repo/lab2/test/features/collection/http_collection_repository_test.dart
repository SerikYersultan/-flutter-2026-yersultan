import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shopping_planner/core/api/api_client.dart';
import 'package:shopping_planner/features/collection/http_collection_repository.dart';
import 'package:shopping_planner/features/collection/shopping_entry.dart';

import 'shopping_entry_test.dart' show entryJson;

void main() {
  test('uses the backend resource and server-assigned id for CRUD', () async {
    final requests = <String>[];
    final api = ApiClient(
      MockClient((request) async {
        requests.add('${request.method} ${request.url.path}');
        expect(request.url.scheme, 'https');
        return switch (request.method) {
          'GET' when request.url.path.endsWith('/entries') => http.Response(
            jsonEncode([entryJson]),
            200,
          ),
          'GET' => http.Response(jsonEncode(entryJson), 200),
          'POST' => () {
            expect(
              request.headers['content-type'],
              startsWith('application/json'),
            );
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            expect(body.containsKey('id'), isFalse);
            return http.Response(jsonEncode({...body, 'id': 9}), 201);
          }(),
          'PUT' => http.Response(request.body, 200),
          'DELETE' => http.Response('', 204),
          _ => throw StateError('Unexpected method'),
        };
      }),
      host: 'backend.example',
    );
    addTearDown(api.close);
    final repository = HttpCollectionRepository(
      api,
      resourcePath: '/api/v1/entries',
    );
    expect((await repository.getAll()).single.id, 1);
    expect((await repository.getById(1)).id, 1);
    final saved = await repository.create(
      ShoppingEntry.fromJson(entryJson).copyWith(id: 0),
    );
    expect(saved.id, 9);
    expect((await repository.update(saved.copyWith(quantity: 3))).quantity, 3);
    await repository.delete(saved.id);
    expect(requests, [
      'GET /api/v1/entries',
      'GET /api/v1/entries/1',
      'POST /api/v1/entries',
      'PUT /api/v1/entries/9',
      'DELETE /api/v1/entries/9',
    ]);
  });
}
