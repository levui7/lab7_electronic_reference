# План разработки приложения «Электронный справочник» (Flutter)

## Цель
Создать простое мобильное приложение для просмотра статического справочника: список статей, поиск по названию/содержанию, фильтр по категориям и экран подробного просмотра статьи. База данных не используется — данные задаются локально (список объектов/JSON).

---

## 1. Подготовка проекта

1.1. Создать Flutter-проект в текущей папке:
```bash
flutter create .
```
(папка уже содержит `agents.md` и `flutter.create`, поэтому используем `flutter create .`, а не создаём вложенную директорию).

1.2. Проверить окружение:
```bash
flutter doctor
flutter --version
```

1.3. Убедиться, что проект запускается:
```bash
flutter run
```

**Результат:** рабочий шаблон Flutter-приложения (Counter App) в корне папки.

---

## 2. Структура проекта

```
lib/
├── main.dart                 # Точка входа, MaterialApp, маршруты
├── models/
│   └── reference_item.dart   # Модель ReferenceItem
├── data/
│   └── reference_data.dart   # Статический список статей (локальные данные)
├── repositories/
│   └── reference_repository.dart # ReferenceRepository: getItems(), search(), getCategories()
├── screens/
│   ├── home_screen.dart      # HomeScreen: список, поиск, фильтр, сайдбар
│   └── detail_screen.dart    # DetailScreen: заголовок и текст статьи
└── theme/
    ├── obsidian_theme.dart   # Палитры Obsidian и ThemeData для двух тем
    └── theme_controller.dart # ThemeController, ThemeScope, ThemeToggle
```

Дополнительно:
```
test/
├── repository_test.dart      # Тесты поиска и фильтрации
└── widget_test.dart          # Тесты экранов (поиск, переход на детальный экран)
```

---

## 3. Модель данных

Файл `lib/models/reference_item.dart`.

Реализовать класс `ReferenceItem` согласно диаграмме классов:

| Поле         | Тип    | Описание              |
|--------------|--------|-----------------------|
| `id`         | `int`  | Уникальный идентификатор |
| `title`      | `String` | Название статьи     |
| `category`   | `String` | Категория статьи    |
| `description`| `String` | Текст статьи        |

- Объявить `final` поля и `const`-конструктор.
- Добавить метод `toJson()` / фабрику `fromJson(Map<String, dynamic>)` (для локальных данных в виде JSON и простоты расширения).
- При необходимости добавить `copyWith()`.

---

## 4. Локальные данные

Файл `lib/data/reference_data.dart`.

- Определить `const List<Map<String, dynamic>> kReferenceItemsJson` (или `List<ReferenceItem>`) с 10–15 статьями.
- Статьи покрывают 3–5 категорий (например: «Биология», «История», «Техника», «География»).
- Текст `description` достаточно длинный, чтобы поиск по содержанию был заметен.
- Данные статические, доступ к ним только через репозиторий.

---

## 5. Репозиторий

Файл `lib/repositories/reference_repository.dart`.

Реализовать класс `ReferenceRepository` по диаграмме:

- `List<ReferenceItem> getItems()` — возвращает все статьи.
- `List<ReferenceItem> search(String query)` — поиск по `title` **и** `description` (без учёта регистра), пустой запрос возвращает все статьи.
- Дополнительно (для фильтра): `List<String> getCategories()` — уникальные категории из данных.
- Дополнительно: `List<ReferenceItem> filter({String? category, String query = ''})` — совмещение поиска и фильтра по категории.

Реализация чистая/синхронная: данные уже в памяти, `await` не нужен. При желании — singleton или `const ReferenceRepository(this._items)` с зависимостью от списка для тестов.

---

## 6. Главный экран (HomeScreen)

Файл `lib/screens/home_screen.dart`.

Состояние: `items`, `query`, `selectedCategory` (nullable `String`).

Виджеты:

- `Scaffold` с `AppBar` (заголовок «Электронный справочник» и кнопка переключения темы `ThemeToggle`).
- Вверху под AppBar — строка `Row`:
  - слева — `DropdownButton<String>` (фильтр по категориям, первый пункт «Все»);
  - справа — `TextField` с `controller`, `onChanged: onSearchChanged`, `InputDecoration` с иконкой поиска и подсказкой «Поиск по справочнику».
- Ниже — `ListView.separated` со списком заметок (`ListTile`): заголовок, категория, короткое превью текста.
- На широких экранах слева отображается сайдбар категорий, на узких — `Drawer`.
- При пустом результате — центрированное сообщение «Ничего не найдено».
- При нажатии на статью — `Navigator.push` на `DetailScreen` с передачей `ReferenceItem`.

Логика:

- `onSearchChanged(String value)` → `setState(() => query = value)`.
- Итоговый список считается через `repository.filter(category: selectedCategory, query: query)`.
- Поиск регистронезависимый, тримминг пробелов; совмещение с фильтром работает одновременно.

---

## 7. Экран статьи (DetailScreen)

Файл `lib/screens/detail_screen.dart`.

- `StatelessWidget`, принимает `final ReferenceItem item` в конструкторе.
- `Scaffold` + `AppBar(title: Text(item.title))` с кнопкой `ThemeToggle`.
- `SingleChildScrollView` с `Padding` и ограничением ширины 760:
  - breadcrumb «Справочник / Категория»;
  - заголовок статьи;
  - тег категории и номер заметки;
  - полный текст `item.description` в выделенном блоке;
  - метаданные «О заметке».
- Кнопка «Назад» отображается стандартным `AppBar` автоматически.

---

## 8. Точка входа и маршрутизация

Файл `lib/main.dart`:

- `runApp(const ReferenceApp())`.
- `ReferenceApp` хранит `ThemeController` и через `ValueListenableBuilder` обновляет `themeMode` у `MaterialApp`.
- `MaterialApp` получает `theme` (светлая Obsidian), `darkTheme` (тёмная Obsidian) и `home: HomeScreen(repository: ReferenceRepository(kReferenceItems))`.
- `ThemeScope` передаёт контроллер темы экранам, `ThemeToggle` вызывает `toggle()`.

---

## 8.1. Стиль Obsidian и переключение темы

Файлы `lib/theme/obsidian_theme.dart` и `lib/theme/theme_controller.dart`.

- `ObsidianPalette.of(context)` возвращает палитру по `Theme.of(context).brightness`: тёмную (`#1E1E1E` / `#252525` / `#7F6DF2`) или светлую (`#FFFFFF` / `#F6F6F6` / `#6C59E0`).
- `ObsidianTheme.data(palette)` собирает `ThemeData`: цвета AppBar, полей ввода, списков, разделителей и подсказок.
- `ThemeController` хранит `ThemeMode` (по умолчанию `ThemeMode.dark`) и методом `toggle()` переключает `dark`/`light`.
- `ThemeScope` — `InheritedNotifier`, через который `ThemeToggle` на обоих экранах получает контроллер и показывает иконку `light_mode_outlined` / `dark_mode_outlined`.
- Выбор темы хранится в памяти в течение сессии; настройки и избранное в БД не сохраняются.

---

## 9. Тестирование

9.1. Юнит-тесты (`test/repository_test.dart`):
- `getItems()` возвращает все статьи.
- `search('')` возвращает всё.
- `search('фотосинтез')` находит по названию без учёта регистра; `search('магмы')` — по тексту статьи.
- `search('неизвестно')` возвращает пустой список.
- `filter(category: ...)` ограничивает список категорией.

9.2. Виджет-тесты (`test/widget_test.dart`):
- Экран показывает список статей.
- Ввод текста в поле поиска уменьшает список.
- Выбор категории в фильтре уменьшает список.
- Тап по статье открывает `DetailScreen` и показывает заголовок/текст.
- Кнопка в AppBar переключает `Theme.of(context).brightness` с `dark` на `light`.

Команды:
```bash
flutter test
flutter analyze
```

**Результат (финальная проверка):** 7 юнит-тестов репозитория и 6 виджет-тестов экранов — `13/13 passed`; `flutter analyze` — `No issues found`. Покрыты: полный список, поиск по тексту и названию без учёта регистра, пустой запрос, отсутствие совпадений, фильтр по категории, совместная работа поиска и фильтра, переход на `DetailScreen`, запуск `ReferenceApp`, переключение темы.

---

## 10. Полировка и проверка

- [x] `const`-конструкторы добавлены где возможно (`ReferenceItem`, `ReferenceRepository`, `HomeScreen`, `DetailScreen`, `ReferenceApp`); где данные создаются runtime — `const` неприменим.
- [x] `dart format lib test` применён; `flutter analyze` — без предупреждений.
- [x] Web проверён: `flutter build web --release` и `flutter run -d web-server --release` завершились успешно.
- [ ] Android-эмулятор/телефон не проверялись: `flutter doctor` сообщает об отсутствии `cmdline-tools` и непринятых лицензиях Android SDK. Это не блокирует MVP; iOS-устройство в окружении отсутствует.
- [x] Поиск и фильтр работают совместно, пустой ввод и пробелы корректно возвращают неотфильтрованный список (покрыто тестами репозитория и виджет-тестами).
- [x] Тёмная и светлая темы Obsidian переключаются кнопкой в AppBar, состояние темы хранится в `ThemeController`.

---

## 11. Критерии готовности (MVP)

- [x] Проект создаётся и запускается (`flutter run -d web-server --release` — успешно).
- [x] Отображается полный список статей на главном экране (12 статей, проверено виджет-тестом с прокруткой).
- [x] Поиск фильтрует по названию и по тексту статьи, регистронезависимо.
- [x] Фильтр слева от строки поиска выбирает категорию, «Все» сбрасывает фильтр.
- [x] Нажатие на статью открывает экран с заголовком, категорией и полным текстом.
- [x] Данные локальные, без БД и без сети.
- [x] Интерфейс оформлен в стиле Obsidian; кнопкой в AppBar переключаются тёмная и светлая темы.
- [x] `flutter test` и `flutter analyze` проходят без ошибок.

**Итог: 8/8 критериев MVP выполнено.** Ограничение проверки: запуск на физическом Android-устройстве не выполнялось из-за настроек SDK в окружении.

---

## 12. Возможные улучшения (вне MVP)

- Сохранение избранного (`shared_preferences`).
- Сортировка по названию/категории.
- Загрузка статей из JSON-файла через `rootBundle`.
- Локализация (ru/en).
- Сохранение выбранной темы между запусками (сейчас переключение действует до перезапуска).
- Дополнительные цветовые схемы Obsidian (Sepia, Nord и др.).
