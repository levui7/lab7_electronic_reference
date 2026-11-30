# План разработки приложения «Электронный справочник» (Flutter)

## Цель
Создать простое мобильное приложение для просмотра и редактирования справочника: список статей, поиск по названию/содержанию, фильтр по категориям, экран подробного просмотра и форма статьи. База данных не используется — данные задаются локально (список объектов/JSON) и сохраняются в `shared_preferences` между запусками.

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
│   └── reference_data.dart   # Стартовый список статей (локальные данные)
├── repositories/
│   └── reference_repository.dart # getItems(), search(), filter(), nextId(), addItem/updateItem, onItemsChanged
├── storage/
│   └── notes_storage.dart    # NotesStorage: loadItems(), saveItems() через shared_preferences
├── screens/
│   ├── home_screen.dart      # HomeScreen: список, поиск, фильтр, сайдбар, кнопка «+»
│   ├── detail_screen.dart    # DetailScreen: заголовок, текст, кнопка редактирования
│   └── editor_screen.dart    # ArticleEditorScreen: форма добавления/редактирования
└── theme/
    ├── obsidian_theme.dart   # Палитры Obsidian и ThemeData для двух тем
    └── theme_controller.dart # ThemeController, ThemeScope, ThemeToggle
```

Дополнительно:
```
test/
├── notes_storage_test.dart   # Тесты сохранения и восстановления статей
├── repository_test.dart      # Тесты поиска, фильтрации, добавления и обновления
└── widget_test.dart          # Тесты экранов, темы, форм и сохранения через UI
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
- Добавлен `copyWith()` — используется формой редактирования для сохранения неизменяемой модели.

---

## 4. Локальные данные

Файл `lib/data/reference_data.dart`.

- Определить `const List<Map<String, dynamic>> kReferenceItemsJson` (или `List<ReferenceItem>`) с 10–15 статьями.
- Статьи покрывают 3–5 категорий (например: «Биология», «История», «Техника», «География»).
- Текст `description` достаточно длинный, чтобы поиск по содержанию был заметен.
- Стартовые данные статические, доступ к ним только через репозиторий; новые записи добавляются через `addItem()` и затем сохраняются в `shared_preferences`.

---

## 5. Репозиторий

Файл `lib/repositories/reference_repository.dart`.

Реализовать класс `ReferenceRepository` по диаграмме:

- `List<ReferenceItem> getItems()` — возвращает все статьи.
- `List<ReferenceItem> search(String query)` — поиск по `title` **и** `description` (без учёта регистра), пустой запрос возвращает все статьи.
- Дополнительно (для фильтра): `List<String> getCategories()` — уникальные категории из данных.
- Дополнительно: `List<ReferenceItem> filter({String? category, String query = ''})` — совмещение поиска и фильтра по категории.
- Для формы: `int nextId()` — следующий свободный идентификатор; `void addItem(ReferenceItem item)` — добавить статью; `void updateItem(ReferenceItem item)` — заменить статью с тем же `id`.
- Необязательный `onItemsChanged` вызывается после `addItem()`/`updateItem()` и получает снимок списка для сохранения.

Конструктор копирует переданный список (`List<ReferenceItem>.from`), поэтому статические/const-списки из тестов остаются неизменными. Операции над списком синхронные; запись в хранилище запускается через `unawaited(...)` и не блокирует UI.

---

## 6. Главный экран (HomeScreen)

Файл `lib/screens/home_screen.dart`.

Состояние: `items`, `query`, `selectedCategory` (nullable `String`).

Виджеты:

- `Scaffold` с `AppBar`: заголовок «Электронный справочник», `ThemeToggle` и кнопка «+» (`Icons.add_outlined`) для новой статьи.
- Вверху под AppBar — строка `Row`:
  - слева — `DropdownButton<String>` (фильтр по категориям, первый пункт «Все»);
  - справа — `TextField` с `controller`, `onChanged: onSearchChanged`, `InputDecoration` с иконкой поиска и подсказкой «Поиск по справочнику».
- Ниже — `ListView.separated` со списком заметок (`ListTile`): заголовок, категория, короткое превью текста и кнопка редактирования в `trailing`.
- На широких экранах слева отображается сайдбар категорий, на узких — `Drawer`.
- При пустом результате — центрированное сообщение «Ничего не найдено».
- При нажатии на статью — `Navigator.push` на `DetailScreen` с передачей `ReferenceItem` и репозитория.
- При нажатии на «+» или карандаш — `Navigator.push` на `ArticleEditorScreen`; после сохранения экран обновляется через `setState`.

Логика:

- `onSearchChanged(String value)` → `setState(() => query = value)`.
- Итоговый список считается через `repository.filter(category: selectedCategory, query: query)`.
- Поиск регистронезависимый, тримминг пробелов; совмещение с фильтром работает одновременно.

---

## 7. Экран статьи (DetailScreen)

Файл `lib/screens/detail_screen.dart`.

- `StatefulWidget`, принимает `ReferenceItem item` и `ReferenceRepository repository`; текущая статья хранится в состоянии, чтобы обновиться после редактирования.
- `Scaffold` + `AppBar(title: Text(item.title))` с кнопками `ThemeToggle` и редактирования (`Icons.edit_outlined`).
- `SingleChildScrollView` с `Padding` и ограничением ширины 760:
  - breadcrumb «Справочник / Категория»;
  - заголовок статьи;
  - тег категории и номер заметки;
  - полный текст `item.description` в выделенном блоке;
  - метаданные «О заметке».
- Кнопка «Назад» отображается стандартным `AppBar` автоматически.

---

## 7.1. Форма статьи (ArticleEditorScreen)

Файл `lib/screens/editor_screen.dart`.

- `StatefulWidget` с тремя `TextEditingController`: название, категория, текст статьи.
- Режим определяется наличием `item`: `null` — создание, иначе редактирование.
- Поля ввода с подписями и сообщениями об ошибках; пустые значения недопустимы.
- `save()`: валидирует поля, вызывает `repository.nextId()` + `addItem()` или `item.copyWith()` + `updateItem()`, затем `Navigator.pop<ReferenceItem>(item)`.
- `Отмена` и иконка закрытия просто делают `Navigator.pop()` без изменений.
- Ключи полей и кнопки сохранения вынесены в `static const Key` для виджет-тестов.

---

## 8. Точка входа и маршрутизация

Файл `lib/main.dart`:

- `main()` асинхронный: `WidgetsFlutterBinding.ensureInitialized()`, затем `NotesStorage.loadItems()` и создание `ReferenceRepository` с `onItemsChanged: storage.saveItems`.
- `runApp(ReferenceApp(repository: repository))`; в тестах можно использовать `const ReferenceApp()` — тогда создаётся репозиторий на стартовых данных.
- `ReferenceApp` хранит `ThemeController` и через `ValueListenableBuilder` обновляет `themeMode` у `MaterialApp`.
- `MaterialApp` получает `theme` (светлая Obsidian), `darkTheme` (тёмная Obsidian) и `home: HomeScreen(repository: _repository)`.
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

## 8.2. Хранение статей (NotesStorage)

Файл `lib/storage/notes_storage.dart`, зависимость `shared_preferences` в `pubspec.yaml`.

- `loadItems()` читает строку по ключу `reference_items_json`, декодирует JSON в `List<ReferenceItem>`; при отсутствии записи или ошибке возвращает стартовые данные из `reference_data.dart`.
- `saveItems(items)` сериализует `toJson()` каждой статьи и записывает JSON обратно.
- `ReferenceRepository` получает `onItemsChanged` при создании и вызывает его после добавления/обновления статьи.
- При запуске `main()` загружает сохранённые статьи и передаёт репозиторий в `ReferenceApp`; после сохранения формы изменения попадают и в список, и в хранилище.
- `shared_preferences` работает на мобильных, десктопе и в вебе; БД не используется.

---

## 9. Тестирование

9.1. Юнит-тесты (`test/repository_test.dart`):
- `getItems()` возвращает все статьи.
- `search('')` возвращает всё.
- `search('фотосинтез')` находит по названию без учёта регистра; `search('магмы')` — по тексту статьи.
- `search('неизвестно')` возвращает пустой список.
- `filter(category: ...)` ограничивает список категорией.
- `nextId()` возвращает следующий идентификатор; `addItem()` добавляет статью и новую категорию; `updateItem()` заменяет статью по `id`.
- `onItemsChanged` получает снимок списка после добавления и обновления.

9.2. Виджет-тесты (`test/widget_test.dart`):
- Экран показывает список статей.
- Ввод текста в поле поиска уменьшает список.
- Выбор категории в фильтре уменьшает список.
- Тап по статье открывает `DetailScreen` и показывает заголовок/текст.
- Кнопка в AppBar переключает `Theme.of(context).brightness` с `dark` на `light`.
- Пустая форма показывает три сообщения об ошибках и не меняет репозиторий.
- Форма добавляет статью: репозиторий и список главного экрана обновляются.
- Редактирование из списка меняет название статьи в репозитории.
- Редактирование с экрана чтения меняет текст статьи и сам экран.
- Добавленная через форму статья попадает в `shared_preferences` и восстанавливается `loadItems()`.

9.3. Тесты хранилища (`test/notes_storage_test.dart`):
- Пустое хранилище даёт стартовые статьи.
- `saveItems()` сохраняет добавленную статью, `loadItems()` её возвращает.
- Повреждённый JSON не ломает запуск — используются стартовые статьи.

Команды:
```bash
flutter test
flutter analyze
```

**Результат (финальная проверка):** 3 теста хранилища, 10 юнит-тестов репозитория и 11 виджет-тестов экранов — `24/24 passed`; `flutter analyze` — `No issues found`. Покрыты: полный список, поиск по тексту и названию без учёта регистра, пустой запрос, отсутствие совпадений, фильтр по категории, добавление и обновление статей, валидация формы, редактирование из списка и с экрана чтения, сохранение/восстановление через `shared_preferences`, запуск `ReferenceApp`, переключение темы.

---

## 10. Полировка и проверка

- [x] `const`-конструкторы добавлены где возможно (`ReferenceItem`, `HomeScreen`, `DetailScreen`, `ArticleEditorScreen`, `ReferenceApp`); `ReferenceRepository` не const, так как копирует список и изменяет его.
- [x] `dart format lib test` применён; `flutter analyze` — без предупреждений.
- [x] Web проверён: `flutter build web --release` и `flutter run -d web-server --release` завершились успешно.
- [ ] Android-эмулятор/телефон не проверялись: `flutter doctor` сообщает об отсутствии `cmdline-tools` и непринятых лицензиях Android SDK. Это не блокирует MVP; iOS-устройство в окружении отсутствует.
- [x] Поиск и фильтр работают совместно, пустой ввод и пробелы корректно возвращают неотфильтрованный список (покрыто тестами репозитория и виджет-тестами).
- [x] Тёмная и светлая темы Obsidian переключаются кнопкой в AppBar, состояние темы хранится в `ThemeController`.
- [x] Добавление и редактирование статей работают через репозиторий и форму с валидацией обязательных полей.
- [x] Статьи сохраняются в `shared_preferences` и загружаются при запуске; повреждённые данные fallback-ятся на стартовые.

---

## 11. Критерии готовности (MVP)

- [x] Проект создаётся и запускается (`flutter run -d web-server --release` — успешно).
- [x] Отображается полный список статей на главном экране (12 статей, проверено виджет-тестом с прокруткой).
- [x] Поиск фильтрует по названию и по тексту статьи, регистронезависимо.
- [x] Фильтр слева от строки поиска выбирает категорию, «Все» сбрасывает фильтр.
- [x] Нажатие на статью открывает экран с заголовком, категорией и полным текстом.
- [x] Данные локальные, без БД и без сети.
- [x] Новая статья добавляется кнопкой «+», существующая редактируется из списка и с экрана чтения.
- [x] Форма проверяет обязательные поля: название, категория и текст.
- [x] Статьи сохраняются между запусками в `shared_preferences`.
- [x] Интерфейс оформлен в стиле Obsidian; кнопкой в AppBar переключаются тёмная и светлая темы.
- [x] `flutter test` и `flutter analyze` проходят без ошибок.

**Итог: 11/11 критериев готовности выполнено.** Ограничение проверки: запуск на физическом Android-устройстве не выполнялось из-за настроек SDK в окружении. Выбранная тема пока не сохраняется между запусками.

---

## 12. Возможные улучшения (вне MVP)

- Сохранение избранных статей.
- Сортировка по названию/категории.
- Загрузка статей из JSON-файла через `rootBundle`.
- Локализация (ru/en).
- Сохранение выбранной темы между запусками через `shared_preferences` (статьи уже сохраняются).
- Дополнительные цветовые схемы Obsidian (Sepia, Nord и др.).
