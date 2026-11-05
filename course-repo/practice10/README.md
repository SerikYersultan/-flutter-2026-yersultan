# Practice 10 — The Data Arrives Later

Flutter async-state demo with a deterministic fake student API, hand-managed loading/error/empty/data states, `FutureBuilder`, cancellable countdown streams, and safely awaited Save handling.

## Run

```bash
flutter pub get
flutter run
```

The home screen links to **By hand**, **FutureBuilder**, and **Countdown**. The Android project scaffold is included; `flutter build apk --debug` was verified during development.

## Verify

```bash
dart format .
flutter analyze
flutter test
```

`unawaited_futures` is enabled. See [NOTES.md](NOTES.md) for the event-loop order, async lifecycle observations, and the intentionally omitted screenshots.
