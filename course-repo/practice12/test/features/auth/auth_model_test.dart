import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';

void main() {
  testWidgets('login stores a token, requests carry it, and logout clears it', (
    tester,
  ) async {
    final store = _MemorySecureStore();
    final auth = AuthModel(store, null);
    addTearDown(auth.dispose);
    final login = auth.login('person@example.com', 'password');
    await tester.pump(const Duration(seconds: 1));
    await login;

    final savedToken = await store.readToken();
    expect(savedToken, startsWith('tok_'));
    final restarted = AuthModel(store, savedToken);
    addTearDown(restarted.dispose);
    expect(restarted.signedIn, isTrue);

    final headers = <String?>[];
    final api = ApiClient(
      MockClient((request) async {
        headers.add(request.headers['authorization']);
        return http.Response('[]', 200);
      }),
      store: store,
    );
    addTearDown(api.close);
    final uri = Uri.https(api.host, '/users');
    await api.get(uri);
    await restarted.logout();
    await api.get(uri);

    expect(headers, ['Bearer $savedToken', null]);
    expect(await store.readToken(), isNull);
    expect(restarted.signedIn, isFalse);
  });
}

class _MemorySecureStore extends SecureStore {
  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}
