import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

import 'user_test.dart' show firstUserJson;

void main() {
  test('404 maps to NotFoundException', () async {
    final repo = HttpUserRepository(
      ApiClient(MockClient((_) async => http.Response('{}', 404))),
    );
    await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
  });

  test('500 maps to ServerException with the status', () async {
    final repo = HttpUserRepository(
      ApiClient(MockClient((_) async => http.Response('{}', 500))),
    );
    await expectLater(
      repo.getById(1),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException maps to NoConnectionException', () async {
    final repo = HttpUserRepository(
      ApiClient(MockClient((_) async => throw const SocketException('down'))),
    );
    await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
  });

  test(
    'numeric latitude maps to BadResponseException naming the field',
    () async {
      final payload = firstUserJson.replaceFirst('"-37.3159"', '-37.3159');
      final repo = HttpUserRepository(
        ApiClient(MockClient((_) async => http.Response('[$payload]', 200))),
      );
      await expectLater(
        repo.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            contains('lat'),
          ),
        ),
      );
    },
  );

  test('create posts JSON and returns the server-assigned user id', () async {
    final draft = User.fromJson(
      jsonDecode(firstUserJson) as Map<String, dynamic>,
    );
    final api = ApiClient(
      MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/users');
        expect(request.headers['content-type'], startsWith('application/json'));
        expect(jsonDecode(request.body), draft.toJson());
        return http.Response(jsonEncode({...draft.toJson(), 'id': 11}), 201);
      }),
    );
    addTearDown(api.close);
    final repository = HttpUserRepository(api);
    expect((await repository.create(draft)).id, 11);
  });

  test(
    'offline uses last good file, and reports missing cache before first load',
    () async {
      final directory = await Directory.systemTemp.createTemp('users-cache-');
      addTearDown(() => directory.delete(recursive: true));
      var offline = true;
      final api = ApiClient(
        MockClient((_) async {
          if (offline) throw const SocketException('down');
          return http.Response('[$firstUserJson]', 200);
        }),
      );
      final repo = HttpUserRepository(
        api,
        cache: UsersCache(directory: () async => directory),
      );
      await expectLater(repo.getAll(), throwsA(isA<NoConnectionException>()));
      offline = false;
      expect((await repo.getAll()).fromCache, isFalse);
      offline = true;
      final saved = await repo.getAll();
      expect(saved.fromCache, isTrue);
      expect(saved.items.single.name, 'Leanne Graham');
      offline = false;
      expect((await repo.getAll()).fromCache, isFalse);
    },
  );
}
