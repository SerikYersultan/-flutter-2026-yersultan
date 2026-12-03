# Users

Клиент JSONPlaceholder из практики 11, продолженный в практиках 12–14. После входа доступны список и карточки пользователей, создание пользователя, фильтр по городу, настройки и профиль.

## Запуск

```sh
flutter pub get
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

Для учебного входа подойдёт корректный email и пароль от восьми символов. Fake-режим содержит двух пользователей и поддерживает создание карточки без сети.

## Проверка

```text
flutter analyze                     → No issues found!
dart format --output=none --set-exit-if-changed . → 0 changed
flutter test                        → 13 passed
tool/check_layers.sh                → без вывода, код выхода 0
```

## Android release

В `android/key.properties` задаются `storeFile` (абсолютный путь к своему upload-keystore), `storePassword`, `keyAlias` и `keyPassword`. Gradle использует конфигурацию release. Версия и номер сборки берутся из `pubspec.yaml`.

```sh
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --release --dart-define-from-file=env/prod.json
```

Для архива `releases/1.0.1+2/` нужны `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` и его `build/symbols/`. В этом окружении Flutter остановил сборку на отсутствии Android SDK. Проверка на телефоне и оформление Release остаются открытыми. Оригинальный чек-лист из лекции нужен для сверки формулировок.

## Проверка релиза по методичке

- [x] Идентификатор приложения задан в `android/app/build.gradle.kts`.
- [x] Версия и номер сборки `1.0.1+2` в `pubspec.yaml`.
- [x] `minSdk`, `targetSdk` и версия поступают из `flutter.*`.
- [x] Ключи, `key.properties` и архивы исключены через `.gitignore`.
- [ ] Upload key с резервной копией и сертификат подписанного APK.
- [x] `env/prod.json` и переключение `USE_FAKES` через `Env`.
- [x] About показывает версию, режим, окружение, хост и лицензии.
- [x] Адаптивная иконка и название Users сгенерированы для платформ.
- [x] Splash, включая ресурсы Android 12, сгенерирован.
- [x] INTERNET и CAMERA объявлены в основном манифесте.
- [x] Пройдены анализатор, форматирование, тесты и проверка слоёв.
- [ ] Размер debug/release, подписанный arm64 APK и символы по версии.
- [ ] AAB и установка arm64 APK на телефон, проверка сети, камеры и ориентации.
- [ ] GitHub Release и снимки About и страницы релиза.
