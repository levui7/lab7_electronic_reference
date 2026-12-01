### Описание
Мобильное приложение «Электронный справочник» предназначено для просмотра и редактирования справочной информации. Пользователь видит список статей, может искать по названию и тексту, фильтровать по категориям, добавлять статьи в избранное, открывать подробное описание, добавлять новые статьи и редактировать существующие. Данные хранятся локально в виде списка объектов/JSON и сохраняются в `shared_preferences` между запусками. База данных не используется; выбранная тема пока не сохраняется. Интерфейс оформлен в стиле Obsidian с тёмной и светлой темами.

### Минимальный MVP
##### Экраны:
- Главный экран — полный список статей
- Строка поиска (вверху главного экрана) — фильтрация по названию/вхождению текста в статью
- Фильтр (слева от Строки поиска на Главном экране) - фильтрация статей по категориям
- Экран статьи — заголовок, текст
- Экран формы статьи — поля «Название», «Категория», «Текст статьи», кнопки «Сохранить» и «Отмена»

##### Функционал
- просмотр списка статей на Главном экране
- поиск по названию в Строке поиска
- поиск по вхождению введенного текста в статью в Строке поиска
- переход на Экран статьи - возможность просматривать содержание статьи: заголовок и текст
- фильтрация статей по категориям
- добавление статьи кнопкой «+» на главном экране
- редактирование статьи из списка и с экрана чтения
- валидация обязательных полей формы (название, категория, текст)
- сохранение статей между запусками через `NotesStorage` (`shared_preferences`)
- переключение тёмной и светлой темы кнопкой в верхней панели экранов

### Визуальный стиль
- Тёмная тема Obsidian: тёмный фон `#1E1E1E`, панель `#252525`, акцент `#7F6DF2`.
- Светлая тема Obsidian: белый фон, светло-серая панель `#F6F6F6`, акцент `#6C59E0`.
- Слева от поиска — выпадающий фильтр категорий; на широких экранах дополнительно отображается сайдбар категорий.
- Статья открывается как заметка: breadcrumb, тег категории, выделенный блок текста и метаданные.

### Диаграмма классов
ReferenceItem
- id: int
- title: String
- category: String
- description: String
+ copyWith(...): ReferenceItem

ReferenceRepository
+ getItems(): List<ReferenceItem>
+ search(query: String): List<ReferenceItem>
+ getCategories(): List<String>
+ filter(category, query): List<ReferenceItem>
+ nextId(): int
+ addItem(item): void
+ updateItem(item): void
- onItemsChanged: Function(List<ReferenceItem>)?

HomeScreen
- items: List<ReferenceItem>
- query: String
+ build()
+ onSearchChanged(String)

DetailScreen
- item: ReferenceItem
- repository: ReferenceRepository
+ build()

ArticleEditorScreen
- repository: ReferenceRepository
- item: ReferenceItem?
+ build()
+ save(): void

NotesStorage
+ loadItems(): Future<List<ReferenceItem>>
+ saveItems(items): Future<void>

ObsidianPalette
- background: Color
- surface: Color
- border: Color
- text: Color
- muted: Color
- accent: Color
+ of(context): ObsidianPalette

ThemeController
- value: ThemeMode
+ toggle()

ThemeToggle
+ build()