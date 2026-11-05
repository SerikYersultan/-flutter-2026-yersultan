import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:students_async/api/fake_api.dart';
import 'package:students_async/countdown_screen.dart';
import 'package:students_async/main.dart';
import 'package:students_async/students_future_screen.dart';
import 'package:students_async/students_screen.dart';

Future<void> completeRequest(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
}

void main() {
  testWidgets('home offers the three required navigation paths', (
    tester,
  ) async {
    await tester.pumpWidget(const StudentsAsyncApp());
    expect(find.text('By hand'), findsOneWidget);
    expect(find.text('FutureBuilder'), findsOneWidget);
    expect(find.text('Countdown'), findsOneWidget);
  });

  testWidgets('manual screen renders loading, empty, and data states', (
    tester,
  ) async {
    final emptyApi = FakeApi(empty: true);
    await tester.pumpWidget(
      MaterialApp(
        home: StudentsScreen(key: const ValueKey('empty'), api: emptyApi),
      ),
    );
    expect(find.text('Loading students…'), findsOneWidget);
    await completeRequest(tester);
    expect(find.text('No students yet'), findsOneWidget);

    final dataApi = FakeApi();
    await tester.pumpWidget(
      MaterialApp(
        home: StudentsScreen(key: const ValueKey('data'), api: dataApi),
      ),
    );
    await completeRequest(tester);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('manual screen displays error and Retry recovers', (
    tester,
  ) async {
    final api = FakeApi()..calls = 2;
    await tester.pumpWidget(MaterialApp(home: StudentsScreen(api: api)));
    await completeRequest(tester);
    expect(api.calls, 3);
    expect(find.text('Could not load students'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('retry')));
    await tester.pump();
    await completeRequest(tester);
    expect(api.calls, 4);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
  });

  testWidgets('FutureBuilder stores one Future across Switch rebuilds', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(MaterialApp(home: StudentsFutureScreen(api: api)));
    await tester.pump();
    await completeRequest(tester);
    expect(find.text('Aida Nurlanova'), findsOneWidget);

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byKey(const ValueKey('compact-switch')));
      await tester.pumpAndSettle();
    }
    expect(api.calls, 1);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
  });

  testWidgets('FutureBuilder renders failed Future and retries', (
    tester,
  ) async {
    final api = FakeApi()..calls = 2;
    await tester.pumpWidget(MaterialApp(home: StudentsFutureScreen(api: api)));
    await tester.pump();
    await completeRequest(tester);
    expect(api.calls, 3);
    expect(find.text('Could not load students'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('retry')));
    await tester.pump();
    await completeRequest(tester);
    expect(api.calls, 4);
    expect(find.text('Aida Nurlanova'), findsOneWidget);
  });

  testWidgets('countdown screen disposes its explicit subscription', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CountdownScreen()));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
