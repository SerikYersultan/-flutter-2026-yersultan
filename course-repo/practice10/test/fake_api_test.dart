import 'package:flutter_test/flutter_test.dart';
import 'package:students_async/api/fake_api.dart';
import 'package:students_async/api/countdown.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FakeApi', () {
    test('returns data twice then fails on every third request', () async {
      final api = FakeApi();

      expect(await api.fetchStudents(), hasLength(6));
      expect(await api.fetchStudents(), hasLength(6));
      await expectLater(
        api.fetchStudents(),
        throwsA(isA<NoConnectionException>()),
      );
      expect(api.calls, 3);
      expect(await api.fetchStudents(), hasLength(6));
    });

    test('can return an empty list', () async {
      final api = FakeApi(empty: true);
      expect(await api.fetchStudents(), isEmpty);
    });

    test('save fails on every second save', () async {
      final api = FakeApi();
      await api.save(6);
      await expectLater(api.save(6), throwsA(isA<StateError>()));
      await api.save(6);
    });
  });

  test('countdown yields values in descending order', () async {
    expect(await countdown(3).toList(), [3, 2, 1, 0]);
  });
}
