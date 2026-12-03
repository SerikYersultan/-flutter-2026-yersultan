import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shopping_planner/features/account/auth_model.dart';
import 'package:shopping_planner/features/account/settings_model.dart';
import 'package:shopping_planner/main.dart';

import '../../core/api/api_client_test.dart' show MemorySecureStore;

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets(
    'login gates the catalogue and fake CRUD works without a network',
    (tester) async {
      final store = MemorySecureStore();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthModel(store, null)),
            ChangeNotifierProvider(
              create: (_) => SettingsModel(
                SharedPreferencesAsync(),
                dark: false,
                query: '',
              ),
            ),
          ],
          child: ShoppingPlannerApp(store: store, useFakes: true),
        ),
      );
      expect(find.text('Catalogue'), findsNothing);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'person@example.com');
      await tester.enterText(fields.at(1), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(store.token, startsWith('tok_'));
      expect(find.text('Catalogue'), findsOneWidget);

      await tester.tap(find.text('Essence Mascara Lash Princess'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to my collection'));
      await tester.pumpAndSettle();
      expect(find.text('Add item'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Add item'), findsNothing);
      expect(find.text('Added to my collection'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('My collection'));
      await tester.pumpAndSettle();
      expect(find.text('Planned: 2'), findsOneWidget);
      await tester.tap(find.text('Essence Mascara Lash Princess').first);
      await tester.pumpAndSettle();
      expect(find.text('Edit item'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '3');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('My collection'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();
      expect(store.token, isNull);
      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    },
  );

  test('settings persist through new prefs and login reload', () async {
    final settings = SettingsModel(
      SharedPreferencesAsync(),
      dark: false,
      query: '',
    );
    addTearDown(settings.dispose);
    final dark = settings.setDark(true);
    expect(settings.dark, isTrue);
    await dark;
    await settings.setQuery('  mascara  ');
    final prefs = SharedPreferencesAsync();
    expect(await prefs.getBool('darkMode'), isTrue);
    expect(await prefs.getString('defaultQuery'), 'mascara');
  });

  test('stored token starts a fresh auth model signed in', () async {
    final store = MemorySecureStore()..token = 'restored-token';
    final model = AuthModel(store, await store.readToken());
    addTearDown(model.dispose);
    expect(model.signedIn, isTrue);
  });
}
