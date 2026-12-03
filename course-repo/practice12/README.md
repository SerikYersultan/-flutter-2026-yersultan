# Practice 12 — Survive a Restart

Users сохраняет тёмный режим, выбранный город и путь к фото в preferences, токен в secure storage, а последние данные в файле `users.json` в Documents. В карточке пользователя открываются почта, телефон и сайт.

## Запуск

```sh
flutter pub get
flutter run
```

Для учебного входа подойдёт корректный email и пароль от восьми символов. Список загружается из JSONPlaceholder. Загрузите его один раз с сетью, чтобы проверить сохранённые данные в авиарежиме.

## Проверка

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
grep -rl 'package:http' lib/
```

Оценки пакетов и результаты эксперимента с версиями приведены в [NOTES.md](NOTES.md). Для сдачи нужны `screenshot_offline_banner.png` и `screenshot_permission_dialog.png`.
