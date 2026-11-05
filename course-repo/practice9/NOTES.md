# Practice 09 — Put It High, Subscribe Low

## Level 1: lifted state

The Level 1 implementation is preserved in Git commit `26a04cd` (`practice9: lifted`).

Adding the requested total to the badge touched **2 constructors in 2 files**, plus the route call site in a third file:

- `BooksScreen` in `lib/books_screen.dart`: added the required `total` parameter.
- `CartBadge` in `lib/cart_badge.dart`: added `total` next to `count`.
- `lib/main.dart`: changed the `Shell` route builder to calculate and pass the total to `BooksScreen` (call-site change; no `Shell` constructor change).

The level-one `BooksScreen.build` printed one screen line and one row line per each of the six book rows: **7 debugPrint lines for one Add tap**, because `setState` lived above `MaterialApp` and rebuilt the route owner and its visible subtree.

## Level 3: provider mistakes

- Loud error from `context.watch<Cart>()` in an event callback (Add's `onPressed`): **"Tried to listen to a value exposed with provider, from outside of the widget tree."** The fix named by provider is `context.read<Cart>()`.
- Silent error from `context.read<Cart>().count` in the badge's `build`: it compiles and runs, but does not subscribe, so the badge remains at its old count. Use `context.watch` or, when selecting a field, `context.select` in `build`.

## Level 4: rebuild measurements

The badge uses `context.select<Cart, int>((cart) => cart.count)`. Quantity changes notify the model but do not change `count`, so they do not rebuild the badge. On the Cart screen, `Consumer<Cart>` passes the current Cart into each row, so a quantity increment updates the total Consumer while an unchanged badge and other screens do not subscribe to that quantity.

Flutter DevTools' widget-build tracker and `debugPrint('badge build')` are both available for measuring. Automated/widget-test validation passes: the badge selector is on `count`, while the `+` control calls `increment`, which changes `total`/quantity but leaves distinct count unchanged. When trying the teacher's manual tracker, press `+` three times with `watch` in the badge (expect 3 badge builds), then with the current `select` (expect 0); removing a book should rebuild the badge once. Capture and add device screenshots if the course submission specifically requires Android screenshots; a Linux desktop app was used for local run verification.

At Level 1, adding one book printed **7** lines (`BooksScreen build` + six `row ...` lines). To see that updating an unrelated cart quantity can affect a screen that subscribes too high, temporarily subscribe to `Cart` from `BooksScreen.build`; the screen and its row builds then run on every quantity notification. The final implementation instead subscribes inside each row only to whether that particular book is in the cart.

## Where does it live?

- Cart: **provided** — both routes and deeply nested controls need shared mutable state, and `Cart` owns the rules and notifications.
- Search text: **ephemeral** — only the Books screen needs this transient input/filter state; it is reset when that screen is recreated.
- Whether the Cart total is expanded/collapsed: **ephemeral** — a local presentation-only preference of the Cart screen, not shared business data.
- Theme mode (if a dark-mode switch is added): **provided** — it affects the whole app, so it belongs high enough for the app theme and relevant controls to share it.

## Screenshots

`screenshot_books.png` and `screenshot_cart.png` are not included: capturing authentic app/device screenshots requires a running Flutter UI/device, which was unavailable during implementation. The app and widget tests are ready to run locally; capture the requested screenshots after launching it on an emulator/device.
