# Practice 11 — A Real Server

## Level 1 — Postman / wire observations

Checked against `https://jsonplaceholder.typicode.com` on 2026-11-12. The user JSON has ten records. The sample contains no absent or null fields. Per the assignment, `website` is still nullable in the Dart model so it can handle a missing or null website.

### Top-level user fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `id` | number | `int` | No |
| `name` | string | `String` | No |
| `username` | string | `String` | No |
| `email` | string | `String` | No |
| `address` | object | `Address` | No |
| `phone` | string | `String` | No |
| `website` | string | `String?` | Yes in the model; present in the sample |
| `company` | object | named record plus `companyBs` | No |

### `address` fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `street` | string | `String` | No |
| `suite` | string | `String` | No |
| `city` | string | `String` | No |
| `zipcode` | string | `String` | No |
| `geo` | object | `Geo` | No |

### `address.geo` fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `lat` | string | `double` | No |
| `lng` | string | `double` | No |

The endpoint sends coordinates as strings, so the model parses them with `double.parse` and writes them back as strings in `toJson()`.
The user response has no date/time field, so there is no value that should be parsed with `DateTime.parse`.

### `company` fields

| Field | JSON type | Dart type | Nullable? |
|---|---|---|---|
| `name` | string | `String` in the named record | No |
| `catchPhrase` | string | `String` in the named record | No |
| `bs` | string | `String` (`companyBs`) | No |

`companyBs` preserves the server's third nested company value so `toJson()` can reproduce the full payload while the requested company record contains `name` and `catchPhrase`.

### Requests checked

| Request | Status | Response |
|---|---:|---|
| `GET /users` | 200 | JSON array of 10 users; `Content-Type: application/json; charset=utf-8` |
| `GET /users/1` | 200 | One user object; JSON content type |
| `GET /users/999` | 404 | Empty JSON object `{}` |
| `POST /users` with `name`, `username`, `email` and JSON content type | 201 | Echoes submitted fields and adds `id: 11`; response includes a `Location` header ending in `/users/11` |
| `GET /users?id=3` | 200 | JSON array containing one user, not a single object |

The live Dart smoke check also completed: it loaded 10 users, round-tripped user 1 through `toJson()` / `fromJson()`, mapped `/users/999` to `NotFoundException`, and received ID 11 from `create()`.

## Level 5 — real-device network proof

The app maps both socket/client connection failures and the 10-second request timeout to `NoConnectionException`, so both cases show the same Offline screen. These measurements require switching the network on a real phone or emulator and have not been run from this workspace:

| Scenario | Measured time |
|---|---|
| Airplane mode | Pending device check |
| Wi-Fi connected to a network without internet | Pending device check (expected around 10 seconds) |

Required DevTools captures are also pending: `screenshot_timeout.png` and `screenshot_200.png`. They are intentionally not represented by placeholders. Browser control was stopped by the computer-use safety layer because it could not confidently identify the current Chrome URL.

To finish these checks, run `flutter run` on the phone/emulator, open DevTools → Network, save the successful `/users` row with its response body as `screenshot_200.png`, then test airplane mode and the Wi-Fi-without-internet case. Record the observed times in this file and save the timeout row (no status, about 10 seconds) as `screenshot_timeout.png`.

## Local verification

- `dart format .` — completed.
- `dart analyze` — `No issues found!` on the project.
- `flutter analyze` — `No issues found!` on a temporary ASCII-path copy of the same project. Running it from the original Cyrillic path caused the Flutter analyzer's LSP request to be truncated.
- `flutter build web` — built successfully.
- `dart run tool/api_smoke.dart` — loaded ten users, verified JSON round-trip, mapped 404, and created a demo user with ID 11.

## Architecture notes

- Only the API client and repository import `package:http`.
- The repository builds `Uri.https` paths, decodes responses, and converts model/JSON failures to `BadResponseException`.
- The model stores only users and loading/error state; screens receive models and typed API exceptions.
- JSONPlaceholder is a demo API. Its POST response reports an assigned ID but does not persist the new user for later GET requests.
