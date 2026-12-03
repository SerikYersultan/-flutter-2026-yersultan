import 'package:fake_list/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders all four states and recovers on Retry', (tester) async {
    await tester.pumpWidget(const FakeListApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PopupMenuButton<DemoResult>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fail next load'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Could not load the list.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Item A'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<DemoResult>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load empty'));
    await tester.pumpAndSettle();
    expect(find.text('No items'), findsOneWidget);
    expect(find.text('Item A'), findsNothing);
  });
}
