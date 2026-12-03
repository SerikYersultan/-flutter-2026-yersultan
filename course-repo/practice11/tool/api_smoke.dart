import 'dart:convert';
import 'dart:io';

import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

Future<void> main() async {
  final api = ApiClient.createDefault();
  final repository = UserRepository(api);

  try {
    final users = await repository.getAll();
    stdout.writeln('loaded ${users.length} users');

    final first = users.first;
    final roundTrip = User.fromJson(first.toJson());
    if (jsonEncode(first.toJson()) != jsonEncode(roundTrip.toJson())) {
      throw StateError('User JSON round-trip did not preserve its data.');
    }
    stdout.writeln('JSON round-trip preserved user ${first.id}');

    try {
      await repository.getById(999);
      throw StateError('GET /users/999 should have returned 404.');
    } on NotFoundException {
      stdout.writeln('GET /users/999 mapped to NotFoundException');
    }

    final created = await repository.create(
      const User(
        id: 0,
        name: 'Practice User',
        username: 'practice_user',
        email: 'practice@example.com',
        phone: '',
        address: Address(
          street: '',
          suite: '',
          city: '',
          zipcode: '',
          geo: Geo(lat: 0, lng: 0),
        ),
        company: (name: '', catchPhrase: ''),
        companyBs: '',
      ),
    );
    stdout.writeln('POST /users returned assigned id ${created.id}');
  } finally {
    api.close();
  }
}
