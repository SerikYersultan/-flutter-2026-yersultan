# Практика 13 — Where Things Go

## Практика 13 · зависимость и trace

До внедрения репозитория в конструктор тест не мог подставить `FakeUserRepository(fail: true)` на этапе arrange. Отдельный StatelessWidget можно сделать `const`, и у него есть собственная граница перестроения. Его видно отдельно в DevTools и можно проверить напрямую.

Во временной копии ответ user 1 содержал число `-37.3159` в `address.geo.lat` вместо строки. Маппинг ошибки был временно отключён для воспроизведения падения при вызове `UsersModel.load()`.

```text
type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api/features/users/geo.dart:9:37)
#1      new Address.fromJson (package:users_api/features/users/address.dart:24:16)
#2      new User.fromJson (package:users_api/features/users/user.dart:39:24)
#3      HttpUserRepository.getAll.<anonymous closure> (package:users_api/features/users/http_user_repository.dart:25:41)
#4      HttpUserRepository._parse (package:users_api/features/users/http_user_repository.dart:70:19)
#5      HttpUserRepository.getAll (package:users_api/features/users/http_user_repository.dart:22:21)
<asynchronous suspension>
#6      UsersModel.load (package:users_api/features/users/users_model.dart:29:22)
<asynchronous suspension>
#7      main.<anonymous closure> (file:///tmp/flutter-2026-assign/trace-users/test/trace_repro_test.dart:19:7)
<asynchronous suspension>
#8      Declarer.test.<anonymous closure>.<anonymous closure> (package:test_api/src/backend/declarer.dart:253:15)
<asynchronous suspension>
#9      Declarer.test.<anonymous closure> (package:test_api/src/backend/declarer.dart:250:11)
<asynchronous suspension>
#10     Invoker._waitForOutstandingCallbacks.<anonymous closure> (package:test_api/src/backend/invoker.dart:318:9)
<asynchronous suspension>
```

Сообщение называет несовпадение double и String. Первый кадр приложения — `geo.dart:9:37`, а кадры 1–6 ведут через вложенный JSON и репозиторий к `UsersModel.load`. Парсер сохраняет строгий контракт API, а граница репозитория превращает нарушение в `BadResponseException` с полем `address.geo.lat`. Тесты проверяют и исходный контракт Geo, и сообщение репозитория.
