# Practice 11 — A Real Server

Flutter app that loads users from JSONPlaceholder, parses nested JSON into immutable Dart models, maps network/status/JSON failures to typed exceptions, and displays those states through Provider.

## Run

```powershell
flutter pub get
flutter run
```

The repository and model can be checked against the live API with:

```powershell
dart run tool/api_smoke.dart
```

## Structure

- `lib/core/api/` — HTTP client, timeout, decoding, and API exceptions.
- `lib/features/users/` — user models, repository, ChangeNotifier model, and screens.
- `NOTES.md` — observed API response shapes/status codes and outstanding real-device network checks.
