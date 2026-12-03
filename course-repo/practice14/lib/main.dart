import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatar = await prefs.getString('avatarPath');
  final host = kDebugMode
      ? (await prefs.getString('apiHost') ?? Env.host)
      : Env.host;
  const store = SecureStore();
  final token = await store.readToken();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: city,
            avatar: avatar,
            host: host,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
      ],
      child: const UsersApiApp(store: store),
    ),
  );
}

class UsersApiApp extends StatelessWidget {
  const UsersApiApp({super.key, required this.store});

  final SecureStore store;

  @override
  Widget build(BuildContext context) {
    final dark = context.select((SettingsModel model) => model.dark);
    final host = context.select((SettingsModel model) => model.host);
    final signedIn = context.select((AuthModel model) => model.signedIn);
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'Users',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
    if (!signedIn) return app;

    return Provider<ApiClient?>(
      key: ValueKey(host),
      create: (_) => Env.useFakes
          ? null
          : ApiClient.createDefault(host: host, store: store),
      dispose: (_, api) => api?.close(),
      child: ChangeNotifierProvider(
        create: (context) {
          final api = context.read<ApiClient?>();
          final UserRepository repo = api == null
              ? FakeUserRepository()
              : HttpUserRepository(
                  api,
                  cache: UsersCache(
                    fileName: host == Env.defaultHost
                        ? 'users.json'
                        : 'users-${Uri.encodeComponent(host)}.json',
                  ),
                );
          final model = UsersModel(repo);
          unawaited(model.load());
          return model;
        },
        child: app,
      ),
    );
  }
}
