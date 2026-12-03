import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shopping_planner/core/api/api_client.dart';
import 'package:shopping_planner/core/api/api_exception.dart';
import 'package:shopping_planner/core/storage/secure_store.dart';

class MemorySecureStore extends SecureStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<void> clear() async {
    token = null;
  }
}

void main() {
  final uri = Uri.https('example.test', '/entries');
  for (final (status, matcher) in [
    (404, isA<NotFoundException>()),
    (500, isA<ServerException>().having((e) => e.status, 'status', 500)),
  ]) {
    test('maps HTTP $status', () async {
      final api = ApiClient(
        MockClient((_) async => http.Response('{}', status)),
      );
      addTearDown(api.close);
      await expectLater(api.get(uri), throwsA(matcher));
    });
  }

  test('maps SocketException', () async {
    final api = ApiClient(
      MockClient((_) async => throw const SocketException('down')),
    );
    addTearDown(api.close);
    await expectLater(api.get(uri), throwsA(isA<NoConnectionException>()));
  });

  test('adds the bearer token, and 401 invalidates the session', () async {
    final store = MemorySecureStore()..token = 'test-token';
    final api = ApiClient(
      MockClient((request) async {
        expect(request.headers['authorization'], 'Bearer test-token');
        return http.Response('{}', 401);
      }),
      store: store,
      onUnauthorized: store.clear,
    );
    addTearDown(api.close);
    await expectLater(api.get(uri), throwsA(isA<UnauthorizedException>()));
    expect(store.token, isNull);
  });
}
