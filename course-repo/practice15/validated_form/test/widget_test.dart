import 'package:flutter_test/flutter_test.dart';
import 'package:validated_form/main.dart';

void main() {
  test(
    'email validator accepts an address and rejects an incomplete email',
    () {
      expect(validateEmail('person@example.com'), isNull);
      expect(validateEmail('person@'), 'Enter a valid email address.');
    },
  );
}
