# Методы и ключевые функции приложения Electronic Reference

Документ описывает, какие функции есть в приложении, за что они отвечают и какими классами и методами реализованы. Для ключевых мест приведены фрагменты кода из проекта.

## 1. Краткое описание ключевых функций

| Функция                  | Краткое описание                                                                        | Основная реализация                                       |
| ------------------------ | --------------------------------------------------------------------------------------- | --------------------------------------------------------- |
| Просмотр списка статей   | Главный экран показывает все статьи с названием, категорией и превью текста.            | `HomeScreen`, `_HomeScreenState._items`                   |
| Поиск                    | Фильтрация по вхождению строки в название или текст статьи без учёта регистра.          | `ReferenceRepository.search()`                            |
| Фильтрация по категориям | Ограничение списка одной категорией; работает совместно с поиском.                      | `ReferenceRepository.filter()`                            |
| Избранное                | Добавление и удаление статьи из избранного, отдельный режим просмотра избранных статей. | `ReferenceRepository.toggleFavorite()`, `getFavorites()`  |
| Просмотр статьи          | Экран с заголовком, категорией, полным текстом и метаданными статьи.                    | `DetailScreen`                                            |
| Добавление статьи        | Создание новой статьи через форму с тремя обязательными полями.                         | `ArticleEditorScreen._save()`                             |
| Редактирование статьи    | Изменение существующей статьи из списка или с экрана чтения.                            | `ArticleEditorScreen`, `ReferenceRepository.updateItem()` |
| Валидация формы          | Проверка, что название, категория и текст не пустые.                                    | `ArticleEditorScreen._save()`                             |
| Сохранение данных        | Сохранение всего списка статей в `shared_preferences` в виде JSON.                      | `NotesStorage`, `ReferenceRepository._notifyChanged()`    |
| Переключение темы        | Переключение светлой и тёмной темы Obsidian; по умолчанию светлая.                      | `ThemeController`, `ThemeToggle`                          |
| Адаптивная компоновка    | Сайдбар категорий на широких экранах и `Drawer` на узких.                               | `HomeScreen.build()`                                      |

## 2. Модель данных: `ReferenceItem`

Файл: `lib/models/reference_item.dart`.

`ReferenceItem` — неизменяемая модель одной статьи. Все поля объявлены как `final`, поэтому изменения выполняются через создание нового объекта методом `copyWith()`.

| Поле          | Тип      | Назначение                      |
| ------------- | -------- | ------------------------------- |
| `id`          | `int`    | Уникальный идентификатор статьи |
| `title`       | `String` | Название                        |
| `category`    | `String` | Категория                       |
| `description` | `String` | Полный текст статьи             |
| `isFavorite`  | `bool`   | Признак нахождения в избранном  |

### 2.1. Конструктор и метод `copyWith()`

```dart
const ReferenceItem({
  required this.id,
  required this.title,
  required this.category,
  required this.description,
  this.isFavorite = false,
});

ReferenceItem copyWith({
  int? id,
  String? title,
  String? category,
  String? description,
  bool? isFavorite,
}) {
  return ReferenceItem(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category ?? this.category,
    description: description ?? this.description,
    isFavorite: isFavorite ?? this.isFavorite,
  );
}
```

`copyWith()` используется при редактировании статьи и при переключении избранного. Например, репозиторий меняет только `isFavorite`, не создавая статью заново вручную:

```dart
final updated = _items[index].copyWith(
  isFavorite: !_items[index].isFavorite,
);
```

### 2.2. Сериализация `toJson()` и `fromJson()`

```dart
factory ReferenceItem.fromJson(Map<String, dynamic> json) {
  return ReferenceItem(
    id: json['id'] as int,
    title: json['title'] as String,
    category: json['category'] as String,
    description: json['description'] as String,
    isFavorite: json['isFavorite'] as bool? ?? false,
  );
}

Map<String, dynamic> toJson() => <String, dynamic>{
  'id': id,
  'title': title,
  'category': category,
  'description': description,
  'isFavorite': isFavorite,
};
```

Важная деталь: `isFavorite` читается через `as bool? ?? false`. Поэтому старые сохранения без этого поля не ломают загрузку — такие статьи просто считаются не избранными.

## 3. Хранение данных: `NotesStorage`

Файл: `lib/storage/notes_storage.dart`.

`NotesStorage` отвечает за связь приложения с `shared_preferences`. База данных не используется. В хранилище лежит одна JSON-строка, содержащая массив всех статей.

Ключ хранения:

```dart
static const String notesKey = 'reference_items_json';
```

### 3.1. Загрузка `loadItems()`

```dart
Future<List<ReferenceItem>> loadItems() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(notesKey);
  if (raw == null || raw.isEmpty) {
    return List<ReferenceItem>.from(kReferenceItems);
  }

  try {
    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = <ReferenceItem>[];
    for (final entry in decoded) {
      if (entry is Map<String, dynamic>) {
        items.add(ReferenceItem.fromJson(entry));
      }
    }
    return items;
  } catch (_) {
    return List<ReferenceItem>.from(kReferenceItems);
  }
}
```

Алгоритм:

1. Получить экземпляр `SharedPreferences`.
2. Прочитать строку по ключу `reference_items_json`.
3. Если строки нет или она пустая — вернуть стартовый список `kReferenceItems`.
4. Декодировать JSON в список `Map<String, dynamic>`.
5. Преобразовать каждую запись в `ReferenceItem` через `fromJson()`.
6. При любой ошибке декодирования вернуть стартовые статьи, чтобы приложение всё равно запустилось.

### 3.2. Сохранение `saveItems()`

```dart
Future<void> saveItems(Iterable<ReferenceItem> items) async {
  final prefs = await SharedPreferences.getInstance();
  final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
  await prefs.setString(notesKey, encoded);
}
```

Технически при каждом изменении перезаписывается весь массив статей. Это простая схема без транзакций, индексов и частичного обновления записей, но для учебного MVP она достаточна.

### 3.3. Стартовые данные

Файл: `lib/data/reference_data.dart`.

Начальный набор статей задан как список JSON-объектов `kReferenceItemsJson`, из которого формируется `kReferenceItems`:

```dart
final List<ReferenceItem> kReferenceItems = kReferenceItemsJson
    .map(ReferenceItem.fromJson)
    .toList();
```

## 4. Репозиторий: `ReferenceRepository`

Файл: `lib/repositories/reference_repository.dart`.

Репозиторий хранит рабочий список статей в памяти и предоставляет операции поиска, фильтрации, добавления, обновления и избранного. Именно он является единым источником данных для экранов.

```dart
ReferenceRepository(Iterable<ReferenceItem> items, {this.onItemsChanged})
  : _items = List<ReferenceItem>.from(items);
```

Конструктор копирует переданный список через `List.from()`, чтобы не изменять исходный `kReferenceItems` из `reference_data.dart`.

### 4.1. Получение данных: `getItems()` и `getFavorites()`

```dart
List<ReferenceItem> getItems() => List<ReferenceItem>.unmodifiable(_items);

List<ReferenceItem> getFavorites() =>
    List<ReferenceItem>.unmodifiable(_items.where((item) => item.isFavorite));
```

Возвращаются неизменяемые представления, чтобы UI не мог случайно изменить внутренний список репозитория в обход методов добавления и обновления.

### 4.2. Поиск `search()`

```dart
List<ReferenceItem> search(String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) {
    return getItems();
  }

  return _items
      .where(
        (item) =>
            item.title.toLowerCase().contains(normalizedQuery) ||
            item.description.toLowerCase().contains(normalizedQuery),
      )
      .toList();
}
```

Поиск:

- обрезает пробелы по краям;
- приводит запрос к нижнему регистру;
- ищет одновременно по `title` и `description`;
- при пустом запросе возвращает весь список.

### 4.3. Категории `getCategories()`

```dart
List<String> getCategories() {
  final categories = _items.map((item) => item.category).toSet().toList()
    ..sort();
  return List<String>.unmodifiable(categories);
}
```

Категории берутся из самих статей, дубликаты убираются через `Set`, затем список сортируется по алфавиту. Отдельного хранилища категорий нет.

### 4.4. Фильтрация `filter()`

```dart
List<ReferenceItem> filter({
  String? category,
  String query = '',
  bool favoritesOnly = false,
}) {
  final results = search(query);
  if (favoritesOnly) {
    return results.where((item) => item.isFavorite).toList();
  }
  if (category == null || category.isEmpty || category == allCategories) {
    return results;
  }

  return results.where((item) => item.category == category).toList();
}
```

Метод объединяет поиск и фильтр. Сначала применяется поиск по строке, затем либо фильтр избранного, либо фильтр по категории. Значение `allCategories` (`"Все"`) означает отсутствие фильтра по категории.

### 4.5. Следующий идентификатор `nextId()`

```dart
int nextId() =>
    _items.fold<int>(
      0,
      (current, item) => item.id > current ? item.id : current,
    ) +
    1;
```

Метод находит максимальный существующий `id` и прибавляет единицу. Счётчик не хранится отдельно, поэтому после удаления статей идентификаторы могут переиспользоваться, но в текущей версии удаление не реализовано.

### 4.6. Добавление `addItem()`

```dart
void addItem(ReferenceItem item) {
  _items.add(item);
  _notifyChanged();
}
```

Новая статья добавляется в конец списка, после чего запускается сохранение.

### 4.7. Обновление `updateItem()`

```dart
void updateItem(ReferenceItem item) {
  final index = _items.indexWhere((existing) => existing.id == item.id);
  if (index == -1) {
    _items.add(item);
  } else {
    _items[index] = item;
  }
  _notifyChanged();
}
```

Если статья с таким `id` уже есть, она заменяется. Если нет — добавляется как новая. Это защищает от потери данных при неожиданном рассинхронизированном состоянии.

### 4.8. Избранное `toggleFavorite()`

```dart
ReferenceItem toggleFavorite(int id) {
  final index = _items.indexWhere((existing) => existing.id == id);
  if (index == -1) {
    throw StateError('Статья с id=$id не найдена');
  }
  final updated = _items[index].copyWith(
    isFavorite: !_items[index].isFavorite,
  );
  _items[index] = updated;
  _notifyChanged();
  return updated;
}
```

Метод переключает `isFavorite`, обновляет статью в списке и возвращает обновлённый объект. Возвращённое значение используется экраном статьи, чтобы сразу обновить иконку закладки.

### 4.9. Сохранение после изменений `_notifyChanged()` и `pendingSave`

```dart
Future<void> _pendingSave = Future<void>.value();

Future<void> get pendingSave => _pendingSave;

void _notifyChanged() {
  final callback = onItemsChanged;
  if (callback == null) {
    return;
  }

  final snapshot = List<ReferenceItem>.unmodifiable(_items);
  _pendingSave = _pendingSave.then((_) async {
    try {
      await callback(snapshot);
    } catch (_) {
      // Keep the queue alive: data stays available in memory.
    }
  });
}
```

Каждое изменение ставит сохранение в очередь `_pendingSave`. Это нужно, чтобы быстрые изменения не записались в неправильном порядке. Снимок списка создаётся сразу через `List.unmodifiable`, поэтому дальнейшие изменения в памяти не влияют на уже поставленную в очередь запись.

`pendingSave` используется формой статьи перед закрытием экрана:

```dart
await widget.repository.pendingSave;
if (mounted) {
  Navigator.of(context).pop<ReferenceItem>(item);
}
```

Так созданная или изменённая статья успевает сохраниться до возврата на предыдущий экран.

## 5. Точка входа и запуск

Файл: `lib/main.dart`.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = NotesStorage();
  final items = await storage.loadItems();
  final repository = ReferenceRepository(
    items,
    onItemsChanged: storage.saveItems,
  );

  runApp(ReferenceApp(repository: repository));
}
```

Порядок запуска:

1. Инициализируется Flutter binding — это нужно для работы плагинов вроде `shared_preferences`.
2. `NotesStorage.loadItems()` читает сохранённые статьи.
3. Создаётся `ReferenceRepository`, в который передаётся загруженный список и callback `storage.saveItems`.
4. Запускается `ReferenceApp`.

`ReferenceApp` создаёт `ThemeController` и передаёт его через `ThemeScope`. `MaterialApp` получает светлую и тёмную темы, а также текущий `themeMode`:

```dart
theme: ObsidianTheme.data(ObsidianPalette.light),
darkTheme: ObsidianTheme.data(ObsidianPalette.dark),
themeMode: mode,
```

Если `ReferenceApp` создан без репозитория (например, в тестах), используется репозиторий на стартовых данных:

```dart
_repository = widget.repository ?? ReferenceRepository(kReferenceItems);
```

## 6. Главный экран: `HomeScreen`

Файл: `lib/screens/home_screen.dart`.

Состояние экрана:

```dart
final TextEditingController _searchController = TextEditingController();
String _query = '';
String _selectedCategory = ReferenceRepository.allCategories;
```

### 6.1. Вычисление отображаемого списка `_items`

```dart
List<ReferenceItem> get _items {
  if (_selectedCategory == ReferenceRepository.favoritesCategory) {
    return widget.repository.filter(query: _query, favoritesOnly: true);
  }
  return widget.repository.filter(category: _selectedCategory, query: _query);
}
```

Если выбрано специальное значение `"Избранное"`, применяется фильтр `favoritesOnly`. Во всех остальных случаях используется обычная фильтрация по категории и поисковой строке.

### 6.2. Поиск `onSearchChanged()`

```dart
void onSearchChanged(String value) {
  setState(() {
    _query = value;
  });
}
```

При вводе текста обновляется состояние, после чего `build()` заново вычисляет список через `_items`.

### 6.3. Выбор категории и режим избранного

```dart
void _selectCategory(String category) {
  setState(() {
    _selectedCategory = category;
  });
}

void _toggleFavoritesView() {
  setState(() {
    _selectedCategory =
        _selectedCategory == ReferenceRepository.favoritesCategory
        ? ReferenceRepository.allCategories
        : ReferenceRepository.favoritesCategory;
  });
}
```

`_toggleFavoritesView()` используется кнопкой-закладкой в `AppBar`: она включает и выключает режим избранного. В режиме избранного заголовок меняется на «Избранные заметки», а пустой список показывает отдельную подсказку.

### 6.4. Переходы на другие экраны

```dart
Future<void> _openItem(ReferenceItem item) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => DetailScreen(item: item, repository: widget.repository),
    ),
  );
  if (context.mounted) {
    setState(() {});
  }
}

Future<void> _openEditor({ReferenceItem? item}) async {
  final saved = await Navigator.of(context).push<ReferenceItem>(
    MaterialPageRoute<ReferenceItem>(
      builder: (_) =>
          ArticleEditorScreen(repository: widget.repository, item: item),
    ),
  );
  if (saved != null && context.mounted) {
    setState(() {});
  }
}
```

После возврата с экрана статьи или формы главный экран вызывает `setState()`, чтобы обновить избранное, изменённое название или список статей.

### 6.5. Кнопка избранного в строке списка

В `trailing` каждой строки находятся две кнопки: избранное и редактирование.

```dart
IconButton(
  icon: Icon(
    item.isFavorite ? Icons.bookmark : Icons.bookmark_border,
    size: 18,
    color: item.isFavorite ? palette.accent : palette.muted,
  ),
  tooltip: item.isFavorite ? 'Убрать из избранного' : 'В избранное',
  onPressed: () {
    setState(() {
      widget.repository.toggleFavorite(item.id);
    });
  },
),
```

Нажатие сразу меняет состояние в репозитории и обновляет иконку. Сохранение запускается внутри `toggleFavorite()` через `onItemsChanged`.

### 6.6. Адаптивность и сайдбар

```dart
final wide = MediaQuery.of(context).size.width >= 760;
```

При ширине от `760` логических пикселей слева показывается постоянный сайдбар категорий. На узких экранах он заменяется на `Drawer`, который открывается кнопкой меню. Сайдбар содержит пункты «Все», «Избранное» и все категории с количеством статей.

## 7. Экран статьи: `DetailScreen`

Файл: `lib/screens/detail_screen.dart`.

Экран хранит собственную копию статьи, чтобы обновляться после редактирования:

```dart
late ReferenceItem _item;

@override
void initState() {
  super.initState();
  _item = widget.item;
}
```

### 7.1. Переключение избранного `_toggleFavorite()`

```dart
void _toggleFavorite() {
  setState(() {
    _item = widget.repository.toggleFavorite(_item.id);
  });
}
```

Метод обновляет локальную статью возвращённым значением из репозитория, поэтому иконка закладки меняется без повторной загрузки экрана.

### 7.2. Редактирование `_openEditor()`

```dart
Future<void> _openEditor() async {
  final saved = await Navigator.of(context).push<ReferenceItem>(
    MaterialPageRoute<ReferenceItem>(
      builder: (_) =>
          ArticleEditorScreen(repository: widget.repository, item: _item),
    ),
  );
  if (saved != null && context.mounted) {
    setState(() {
      _item = saved;
    });
  }
}
```

После сохранения формы экран чтения подменяет локальную статью новым объектом и сразу показывает изменённый заголовок и текст.

## 8. Форма статьи: `ArticleEditorScreen`

Файл: `lib/screens/editor_screen.dart`.

Форма используется и для создания, и для редактирования. Режим определяется наличием `item`:

```dart
bool get _isEditing => widget.item != null;
```

При открытии поля заполняются текущими значениями:

```dart
_titleController.text = widget.item?.title ?? '';
_categoryController.text = widget.item?.category ?? '';
_descriptionController.text = widget.item?.description ?? '';
```

### 8.1. Валидация и сохранение `_save()`

```dart
Future<void> _save() async {
  final title = _titleController.text.trim();
  final category = _categoryController.text.trim();
  final description = _descriptionController.text.trim();

  setState(() {
    _titleError = title.isEmpty ? 'Введите название статьи' : null;
    _categoryError = category.isEmpty ? 'Укажите категорию' : null;
    _descriptionError = description.isEmpty ? 'Добавьте текст статьи' : null;
  });

  if (_titleError != null ||
      _categoryError != null ||
      _descriptionError != null) {
    return;
  }

  final ReferenceItem item;
  if (_isEditing) {
    item = widget.item!.copyWith(
      title: title,
      category: category,
      description: description,
    );
    widget.repository.updateItem(item);
  } else {
    item = ReferenceItem(
      id: widget.repository.nextId(),
      title: title,
      category: category,
      description: description,
    );
    widget.repository.addItem(item);
  }

  await widget.repository.pendingSave;
  if (mounted) {
    Navigator.of(context).pop<ReferenceItem>(item);
  }
}
```

Технические особенности:

- значения полей обрезаются через `trim()`;
- пустые поля не проходят валидацию;
- при редактировании сохраняются прежние `id` и `isFavorite` благодаря `copyWith()`;
- при создании новый `id` выдаёт `nextId()`;
- перед закрытием экрана форма ждёт завершения записи в хранилище.

### 8.2. Ключи для тестов

```dart
static const Key titleFieldKey = Key('article-editor-title');
static const Key categoryFieldKey = Key('article-editor-category');
static const Key descriptionFieldKey = Key('article-editor-description');
static const Key saveButtonKey = Key('article-editor-save');
```

Ключи позволяют виджет-тестам находить поля и кнопку сохранения независимо от текста интерфейса.

## 9. Тема оформления

Файлы:

- `lib/theme/theme_controller.dart`
- `lib/theme/obsidian_theme.dart`

### 9.1. `ThemeController`

```dart
class ThemeController extends ValueNotifier<ThemeMode> {
  ThemeController([super.value = ThemeMode.light]);

  bool get isDark => value != ThemeMode.light;

  void toggle() {
    value = isDark ? ThemeMode.light : ThemeMode.dark;
  }
}
```

`ThemeController` наследуется от `ValueNotifier<ThemeMode>`. По умолчанию установлена светлая тема `ThemeMode.light`. Метод `toggle()` переключает её на тёмную и обратно.

### 9.2. `ThemeScope` и `ThemeToggle`

`ThemeScope` — это `InheritedNotifier`, через который любой экран получает доступ к контроллеру темы:

```dart
static ThemeController? maybeOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<ThemeScope>()?.notifier;
```

`ThemeToggle` читает контроллер из `ThemeScope`, определяет текущую яркость через `Theme.of(context).brightness` и показывает кнопку с иконкой солнца или луны.

### 9.3. Палитры `ObsidianPalette` и `ObsidianTheme`

`ObsidianPalette` содержит два набора цветов:

- `ObsidianPalette.dark` — тёмный фон `#1E1E1E`, панели `#252525`, акцент `#7F6DF2`;
- `ObsidianPalette.light` — белый фон, панели `#F6F6F6`, акцент `#6C59E0`.

Палитра выбирается по текущей теме:

```dart
static ObsidianPalette of(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark ? dark : light;
```

`ObsidianTheme.data(palette)` собирает из палитры полноценный `ThemeData`: цвета `AppBar`, полей ввода, списков, разделителей, подсказок и выделения текста.

## 10. Полный путь сохранения данных

1. Пользователь добавляет статью, редактирует её или нажимает закладку.
2. Экран вызывает метод репозитория: `addItem()`, `updateItem()` или `toggleFavorite()`.
3. Репозиторий меняет список `_items` в памяти.
4. `_notifyChanged()` создаёт неизменяемый снимок списка и добавляет запись в очередь `_pendingSave`.
5. Из очереди вызывается `onItemsChanged`, то есть `NotesStorage.saveItems()`.
6. `saveItems()` сериализует весь список через `toJson()` и записывает JSON-строку в `shared_preferences` по ключу `reference_items_json`.
7. При следующем запуске `main()` вызывает `loadItems()`, декодирует JSON и создаёт репозиторий с восстановленным списком.

## 11. Особенности хранения

- База данных не используется: нет SQLite, Drift, Hive, сервера или сетевых запросов.
- В `shared_preferences` хранится одна JSON-строка со всем массивом статей.
- Избранное хранится внутри каждой статьи полем `isFavorite`, а не отдельным списком.
- Выбранная тема не сохраняется между запусками: `ThemeController` живёт только в памяти.
- Повреждённый JSON не блокирует запуск: `loadItems()` возвращает стартовые статьи.
- На веб-версии `shared_preferences` использует `localStorage`, привязанный к origin. Для стабильного сохранения между запусками нужен фиксированный порт, например:

```bash
flutter run -d chrome --web-port 8080
```

## 12. Проверка

```bash
flutter analyze
flutter test
```

Тесты покрывают поиск, фильтрацию, избранное, добавление и редактирование статей, валидацию формы, переключение темы и восстановление данных из `shared_preferences` после перезапуска.
