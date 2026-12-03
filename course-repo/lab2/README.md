# Shopping Planner — a Flutter REST client

Shopping Planner помогает добавлять товары из публичного каталога в личный план покупок и отмечать уже купленные.

## Запуск

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
```

Учебный вход принимает email и пароль от восьми символов. Fake-режим работает с предсказуемыми данными, включая создание, изменение и удаление записей до окончания сессии.

Для реального CRUD запустите json-server из этой папки в отдельном терминале. Команда использует версию API с числовыми ID.

```sh
cp backend/db.json /tmp/shopping-planner-db.json
npx --yes json-server@0.17.4 --watch /tmp/shopping-planner-db.json --host 127.0.0.1 --port 3000
```

На эмуляторе Android запустите `flutter run --dart-define=COLLECTION_HOST=10.0.2.2:3000`. Каталог загружается из `dummyjson.com` в обоих случаях. Для релиза укажите HTTPS-хост сервиса в `env/prod.json` и при необходимости `COLLECTION_PATH`, например `/api/v1/entries`. Реальному сервису нужны числовые ID, поля из `backend/db.json` и POST/GET/PUT/DELETE.

## Архитектура

- `features/` содержит каталог, коллекцию и аккаунт с локальными настройками.
- `core/api/` отправляет HTTP-запросы с таймаутом и отображает статусы на `ApiException`.
- Репозитории подставляются в `main.dart`, а модели работают через интерфейсы.
- SharedPreferences хранит настройки, SecureStore — токен, файл в Documents — каталог.
- `flutter test` проверяет модели, HTTP, Retry и основной сценарий входа и сохранения.

## Проверка

- `flutter analyze` — No issues found.
- `dart format --output=none --set-exit-if-changed .` — 0 changed.
- `flutter test` — 22 теста, включая модели, HTTP-контракты и widget-тесты.
- `tool/check_layers.sh` — без вывода, код выхода 0.

## Команда

| Область | Владелец | Рецензент |
|---|---|---|
| Каталог | Заполняется командой | Заполняется командой |
| Коллекция | Заполняется командой | Заполняется командой |
| Аккаунт, настройки и профиль | Заполняется командой | Заполняется командой |
| Общий код, тесты и выпуск | Заполняется командой | Заполняется командой |

Полное распределение работы и адреса API находятся в [TEAM.md](TEAM.md).

## Решения в коде

1. DummyJSON выполняет поиск на сервере, а отправка по Done даёт один запрос на введённый текст.
2. json-server предоставляет CRUD и сохраняет данные в локальном файле.
3. HTTP для локального mock доступен в Android debug только для loopback и адреса эмулятора.
4. Bearer-заголовок добавляет ApiClient при запросах к коллекции.
5. Каталог возвращает последние сохранённые результаты при отсутствии сети и помечает их баннером.
6. Коллекция обновляется по ответам сервера, а удаление требует подтверждения.
7. Контроллеры принадлежат форме, поэтому ввод переживает перестроения.
8. Счётчик планируемых покупок вычисляется в модели и подписан через `select`.

## Release

Используйте свой `android/key.properties` с `keyAlias`, `keyPassword`, `storeFile` и `storePassword`.

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Для релиза нужны Android SDK, upload key, HTTPS CRUD и проверка установленного arm64 APK по мобильной сети. Путь для архива указан в `.gitignore` как `releases/`. Для README нужны снимки каталога и offline/error view. Сборка требует Android SDK, которого нет в проверенном окружении.

## Проверка релиза по методичке

- [x] Собственный applicationId.
- [x] Версия из pubspec и версии SDK из flutter.*.
- [x] Секреты исключены правилами .gitignore.
- [ ] Подписанный APK, сертификат и резервная копия upload key.
- [x] Конфиг prod и About с режимом, окружением, хостами и лицензиями.
- [x] Офлайн-режим USE_FAKES, проверенный widget-тестом.
- [x] Иконка, splash, название и ресурсы Android 12.
- [x] INTERNET, CAMERA и объяснения для iOS.
- [x] Поиск DummyJSON и CRUD json-server проверены по HTTP.
- [ ] HTTPS CRUD для prod и проверка обоих API из APK.
- [x] Анализатор, формат, тесты и проверка слоёв.
- [ ] Обфусцированный arm64 APK и архив символов.
- [ ] Установка файла на телефон, проверка по мобильной сети.
- [ ] Два GitHub Releases, снимки и подтверждение команды.
