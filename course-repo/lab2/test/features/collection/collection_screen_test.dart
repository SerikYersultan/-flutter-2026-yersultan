import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shopping_planner/features/collection/collection_model.dart';
import 'package:shopping_planner/features/collection/collection_screen.dart';
import 'package:shopping_planner/features/collection/fake_collection_repository.dart';

void main() {
  testWidgets('collection Retry recovers and delete requires confirmation', (
    tester,
  ) async {
    final repo = FakeCollectionRepository(fail: true);
    final model = CollectionModel(repo);
    addTearDown(model.dispose);
    await model.load();
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const CollectionScreen(),
        ),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Planned: 1'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete item?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Planned: 0'), findsOneWidget);
  });
}
