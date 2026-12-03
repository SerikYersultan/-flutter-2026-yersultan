import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry starts loading', (
    tester,
  ) async {
    final fake = FakeUserRepository(
      fail: true,
      delay: const Duration(milliseconds: 100),
    );
    final model = UsersModel(fake);
    addTearDown(model.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: const UsersScreen(),
        ),
      ),
    );
    final initial = model.load();
    await tester.pump(const Duration(milliseconds: 100));
    await initial;
    await tester.pump();
    expect(find.text('No connection'), findsOneWidget);
    fake.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
  });
}
