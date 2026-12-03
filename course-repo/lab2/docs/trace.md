# Ошибка преобразования JSON

Во временной копии проекта в `Dimensions.fromObject` стояло `as double` для `width`. Тест подал `{"width":12,"height":12.4,"depth":30}`.

```text
type 'int' is not a subtype of type 'double' in type cast
package:shopping_planner/features/catalogue/dimensions.dart 18:36  new Dimensions.fromObject
package:shopping_planner/features/catalogue/dimensions.dart 15:18  new Dimensions.fromJson
test/features/catalogue/product_test.dart 15:35                    main.<fn>
```

Сообщение указывает на целое число в месте приведения к double. Первый кадр проекта, `dimensions.dart:18:36`, указывает на поле ширины. Оно читается через `Dimensions.fromJson` из теста.

Исправление использует `num.toDouble()` для ширины, высоты и глубины. Тест `integer and double dimensions decode as doubles` проверяет оба числовых типа, а `invalid nested dimensions identify the field` проверяет, что строка остаётся ошибкой.
