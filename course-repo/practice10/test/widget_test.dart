import 'package:flutter_test/flutter_test.dart';
import 'package:students_async/main.dart';

void main() {
  testWidgets('home screen provides all Practice 10 demos', (tester) async {
    await tester.pumpWidget(const StudentsAsyncApp());

    expect(find.text('By hand'), findsOneWidget);
    expect(find.text('FutureBuilder'), findsOneWidget);
    expect(find.text('Countdown'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
