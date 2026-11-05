# Practice 09 — Shop: Put It High, Subscribe Low

Flutter shop demo for learning lifted widget state and Provider/`ChangeNotifier` state management. The completed app starts on a searchable Books screen, shows the distinct-book count on the cart badge, and shares a quantity-aware cart with the Cart route.

## Run

```bash
flutter pub get
flutter run
```

## Verify

```bash
dart format .
flutter analyze
flutter test
```

The Level 1 lifted-state implementation is preserved in Git history in commit `26a04cd` (`practice9: lifted`). The current implementation uses a `ChangeNotifierProvider` above `MaterialApp`; cart logic is in `lib/models/cart.dart`. See [NOTES.md](NOTES.md) for the assignment notes, rebuild reasoning, and the remaining manual device checks.
