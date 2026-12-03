import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
// import 'features/users/fake_user_repository.dart'; // For the classroom demo.
import 'features/users/http_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final city = await prefs.getString('cityFilter');
  final avatar = await prefs.getString('avatarPath');
  const store = SecureStore();
  final token = await store.readToken();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              SettingsModel(prefs, dark: dark, city: city, avatar: avatar),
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
    final signedIn = context.select((AuthModel model) => model.signedIn);
    final app = MaterialApp(
      key: ValueKey(signedIn),
      title: 'Users API',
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

    return Provider<ApiClient>(
      create: (_) => ApiClient.createDefault(store: store),
      dispose: (_, api) => api.close(),
      child: ChangeNotifierProvider(
        create: (context) {
          final UserRepository repo = HttpUserRepository(
            context.read<ApiClient>(),
          );
          // final UserRepository repo = FakeUserRepository();
          final model = UsersModel(repo);
          unawaited(model.load());
          return model;
        },
        child: app,
      ),
    );
  }
}
