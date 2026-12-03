# Practice 13 — Where Things Go

Функции практики 12 сохранены. Код организован по областям в `lib/features/` и `lib/core/`. `UsersModel` принимает интерфейс `UserRepository`, а выбор реализации находится в `lib/main.dart`. Тесты используют `FakeUserRepository` и `MockClient`.

## Запуск

```sh
flutter pub get
flutter run
```

Для учебного входа подойдёт корректный email и пароль от восьми символов. Для демонстрации без сети временно переключите импорт и строку создания репозитория с HTTP на fake в `lib/main.dart`. После демонстрации верните HTTP-реализацию.

Разбор ошибки `address.geo.lat` приведён в [NOTES.md](NOTES.md).

## Проверка

```text
flutter analyze                                   No issues found!
dart format --output=none --set-exit-if-changed .  0 changed
flutter test                                      13 passed
tool/check_layers.sh                              без вывода
```
