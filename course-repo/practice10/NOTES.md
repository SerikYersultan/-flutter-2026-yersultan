# Practice 10 — The Data Arrives Later

## Level 1: event order

The lecture's main() probe prints `A`, schedules a two-second `B`, then prints `C`; it also attaches a `then` to the delayed fetch. Expected order: **A, C, first app frame; after about two seconds: B and 6 students**. After executing the probe, actual order: **A, C** synchronously, the app's first frame, then **B** and **6 students** when the timers complete. This result was observed in the fake-API/event-loop probe during implementation. The temporary probe code was removed from `main.dart` as required.

The fake API increments and prints a call number at request start; calls 3, 6, ... throw `NoConnectionException` after the delay. `save` throws `Bad state: server rejected 6` on every even save call.

## Level 2: mounted guards

If both mounted guards are deliberately removed and Back is pressed before the two-second fetch completes, Flutter reports:

`setState() called after dispose(): _StudentsScreenState#...`

The state identity suffix changes per run. This is the first line of Flutter's diagnostic; the guards are restored in `_load`, and a widget test verifies leaving during the pending fetch causes no exception.

## Level 3: FutureBuilder

The Future is assigned once in `initState` and passed from `_future`, not recreated in `build`. The Compact switch changes list density without starting another request; only Retry replaces the future.

## Level 4: countdown cancellation

- StreamBuilder version A: leaving the screen lets StreamBuilder cancel its stream subscription; the async generator stops at its pending delay and no further `tick` lines should appear.
- Explicit-listener version B: `dispose` calls `_sub.cancel()`, so leaving mid-count cancels the generator at its next await and stops later ticks. If cancellation is deliberately removed, the listener remains and later ticks attempt `setState` after dispose, reproducing the same diagnostic.

## Level 5: save errors

The deliberately un-awaited save would pop immediately and later produce `Unhandled Exception: Bad state: server rejected 6` on the second save; the user sees a success navigation even though the request failed. The implemented handler awaits, reports `StateError` in a SnackBar and pops only after success. While the request is active, `_saving` disables the button and shows a spinner.

## UI capture

Per request, this submission skips screenshots. `screenshot_error.png` and `screenshot_countdown.png` are therefore intentionally omitted.
