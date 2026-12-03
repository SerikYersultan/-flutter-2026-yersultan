import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  test('load exposes the two fake users', () async {
    final model = UsersModel(FakeUserRepository());
    addTearDown(model.dispose);
    await model.load();
    expect(model.items, hasLength(2));
    expect(model.loading, isFalse);
    expect(model.error, isNull);
    expect(model.inCity('Gwenborough').single.name, 'Leanne Graham');
  });

  test('load exposes NoConnection and clears loading', () async {
    final model = UsersModel(FakeUserRepository(fail: true));
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
  });

  test(
    'leaving the session during a load does not notify a disposed model',
    () async {
      final model = UsersModel(FakeUserRepository());
      final pending = model.load();
      model.dispose();
      await pending;
    },
  );
}
