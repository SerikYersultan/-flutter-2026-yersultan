import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/geo.dart';
import 'package:users_api/features/users/user.dart';

const firstUserJson = '''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {"lat": "-37.3159", "lng": "81.1496"}
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

void main() {
  test('parses user 1 and round-trips the nested fields', () {
    final json = jsonDecode(firstUserJson) as Map<String, dynamic>;
    final user = User.fromJson(json);
    expect(user.name, 'Leanne Graham');
    expect(user.address.city, 'Gwenborough');
    expect(user.address.geo.lat, -37.3159);
    expect(user.toJson(), json);
  });

  test('rejects a string id', () {
    final json = jsonDecode(firstUserJson) as Map<String, dynamic>;
    expect(
      () => User.fromJson({...json, 'id': '1'}),
      throwsA(isA<TypeError>()),
    );
  });

  test('Geo rejects numeric latitude in the JSONPlaceholder contract', () {
    expect(
      () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
      throwsA(isA<TypeError>()),
    );
  });
}
