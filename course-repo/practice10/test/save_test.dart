import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:students_async/api/fake_api.dart';
import 'package:students_async/students_screen.dart';

class SaveTestHome extends StatelessWidget {
  const SaveTestHome({super.key, required this.api});

  final FakeApi api;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(
        onPressed: () => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(builder: (_) => StudentsScreen(api: api)),
        ),
        child: const Text('Open students'),
      ),
    ),
  );
}

void main() {
  testWidgets('Save pops only on success and displays server rejection', (
    tester,
  ) async {
    final api = FakeApi();
    await tester.pumpWidget(MaterialApp(home: SaveTestHome(api: api)));
    await tester.tap(find.text('Open students'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Aida Nurlanova'), findsOneWidget);

    final saveButton = find.byKey(const ValueKey('save-button'));
    tester.widget<FloatingActionButton>(saveButton).onPressed!();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Open students'), findsOneWidget);

    await tester.tap(find.text('Open students'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Aida Nurlanova'), findsOneWidget);

    final secondSave = tester
        .widget<FloatingActionButton>(find.byKey(const ValueKey('save-button')))
        .onPressed!;
    secondSave();
    await tester.pump();
    expect(
      tester
          .widget<FloatingActionButton>(
            find.byKey(const ValueKey('save-button')),
          )
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('server rejected 6'), findsOneWidget);
    expect(find.byType(StudentsScreen), findsOneWidget);
  });
}
