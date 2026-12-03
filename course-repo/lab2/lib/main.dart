import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/secure_store.dart';
import 'features/account/about_screen.dart';
import 'features/account/auth_model.dart';
import 'features/account/login_screen.dart';
import 'features/account/settings_model.dart';
import 'features/account/settings_screen.dart';
import 'features/catalogue/catalogue_cache.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/catalogue/product.dart';
import 'features/catalogue/product_detail_screen.dart';
import 'features/collection/collection_model.dart';
import 'features/collection/collection_screen.dart';
import 'features/collection/entry_form_screen.dart';
import 'features/collection/fake_collection_repository.dart';
import 'features/collection/http_collection_repository.dart';
import 'features/collection/shopping_entry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  const store = SecureStore();
  final token = await store.readToken();
  final dark = await prefs.getBool('darkMode') ?? false;
  final query = await prefs.getString('defaultQuery') ?? '';
  final avatar = await prefs.getString('avatarPath');
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, dark: dark, query: query, avatar: avatar),
        ),
      ],
      child: const ShoppingPlannerApp(store: store),
    ),
  );
}

class ShoppingPlannerApp extends StatelessWidget {
  const ShoppingPlannerApp({
    super.key,
    required this.store,
    this.useFakes = Env.useFakes,
  });

  final SecureStore store;
  final bool useFakes;

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select((AuthModel auth) => auth.signedIn);
    final dark = context.select((SettingsModel settings) => settings.dark);
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'Shopping Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const CatalogueScreen() : const LoginScreen(),
      onGenerateRoute: signedIn ? _route : null,
    );
    if (!signedIn) return app;

    return Provider<ApiClient?>(
      create: (context) => useFakes
          ? null
          : ApiClient.createDefault(
              onUnauthorized: context.read<AuthModel>().logout,
            ),
      dispose: (_, api) => api?.close(),
      child: _session(app),
    );
  }

  Widget _session(Widget app) {
    return Provider<_CollectionApi>(
      create: (context) => (
        api: useFakes
            ? null
            : ApiClient.createDefault(
                host: Env.collectionHost,
                store: store,
                onUnauthorized: context.read<AuthModel>().logout,
              ),
      ),
      dispose: (_, client) => client.api?.close(),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (context) {
              final api = context.read<ApiClient?>();
              final repo = api == null
                  ? FakeCatalogueRepository()
                  : HttpCatalogueRepository(api, const CatalogueCache());
              final model = CatalogueModel(
                repo,
                query: context.read<SettingsModel>().query,
              );
              unawaited(model.load());
              return model;
            },
          ),
          ChangeNotifierProvider(
            create: (context) {
              final api = context.read<_CollectionApi>().api;
              final repo = api == null
                  ? FakeCollectionRepository()
                  : HttpCollectionRepository(
                      api,
                      localHttp: Env.localCollection,
                      resourcePath: Env.collectionPath,
                    );
              final model = CollectionModel(repo);
              unawaited(model.load());
              return model;
            },
          ),
        ],
        child: app,
      ),
    );
  }

  Route<dynamic>? _route(RouteSettings settings) {
    final screen = switch ((settings.name, settings.arguments)) {
      (Routes.detail, final Product product) => ProductDetailScreen(
        product: product,
      ),
      (Routes.collection, _) => const CollectionScreen(),
      (Routes.form, final ShoppingEntry entry) => EntryFormScreen(entry: entry),
      (Routes.settings, _) => const SettingsScreen(),
      (Routes.about, _) => const AboutScreen(),
      _ => null,
    };
    return screen == null
        ? null
        : MaterialPageRoute<dynamic>(
            settings: settings,
            builder: (_) => screen,
          );
  }
}

typedef _CollectionApi = ({ApiClient? api});
