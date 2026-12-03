import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shopping_planner/features/catalogue/catalogue_model.dart';
import 'package:shopping_planner/features/catalogue/catalogue_screen.dart';
import 'package:shopping_planner/features/catalogue/fake_catalogue_repository.dart';

void main() {
  testWidgets('catalogue shows offline error and Retry recovers', (
    tester,
  ) async {
    final repo = FakeCatalogueRepository(fail: true);
    final model = CatalogueModel(repo);
    addTearDown(model.dispose);
    await model.load();
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const CatalogueScreen(),
        ),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Essence Mascara Lash Princess'), findsOneWidget);
  });
}
