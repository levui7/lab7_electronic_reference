import 'package:flutter_test/flutter_test.dart';
import 'package:lab7_electronic_reference/data/reference_data.dart';
import 'package:lab7_electronic_reference/main.dart';
import 'package:lab7_electronic_reference/repositories/reference_repository.dart';
import 'package:lab7_electronic_reference/screens/detail_screen.dart';
import 'package:lab7_electronic_reference/screens/editor_screen.dart';
import 'package:lab7_electronic_reference/screens/home_screen.dart';
import 'package:lab7_electronic_reference/storage/notes_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpHomeWithRepository(
  WidgetTester tester,
  ReferenceRepository repository,
) async {
  await tester.pumpWidget(
    MaterialApp(home: HomeScreen(repository: repository)),
  );
}

Future<void> _pumpHome(WidgetTester tester) async {
  await _pumpHomeWithRepository(tester, ReferenceRepository(kReferenceItems));
}

void main() {
  testWidgets('ReferenceApp открывает справочник', (WidgetTester tester) async {
    await tester.pumpWidget(const ReferenceApp());

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Electronic Reference'), findsOneWidget);
  });

  testWidgets('главный экран показывает все статьи', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    expect(find.byType(ListTile), findsWidgets);
    expect(find.text('Фотосинтез'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();

    expect(find.text('Пустыни'), findsOneWidget);
  });

  testWidgets('поиск фильтрует список по тексту статьи', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.enterText(find.byType(TextField), 'магмы');
    await tester.pump();

    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('Вулканы'), findsOneWidget);
    expect(find.text('Фотосинтез'), findsNothing);
  });

  testWidgets('фильтр по категории уменьшает список', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(DropdownMenuItem<String>, 'География'),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(3));
    expect(find.text('Фотосинтез'), findsNothing);
  });

  testWidgets('тап по статье открывает DetailScreen', (
    WidgetTester tester,
  ) async {
    await _pumpHome(tester);

    await tester.tap(find.widgetWithText(ListTile, 'ДНК'));
    await tester.pumpAndSettle();

    expect(find.byType(DetailScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(DetailScreen),
        matching: find.text('Молекула, хранящая наследственную информацию.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('переключатель меняет тему со светлой на тёмную', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ReferenceApp());

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.light,
    );
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.dark,
    );
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });

  testWidgets('кнопка в списке добавляет статью в избранное', (
    WidgetTester tester,
  ) async {
    final repository = ReferenceRepository(kReferenceItems);
    await _pumpHomeWithRepository(tester, repository);

    final tile = find.widgetWithText(ListTile, 'Фотосинтез');
    await tester.tap(
      find.descendant(of: tile, matching: find.byIcon(Icons.bookmark_border)),
    );
    await tester.pump();

    expect(repository.search('Фотосинтез').single.isFavorite, isTrue);
    expect(
      find.descendant(of: tile, matching: find.byIcon(Icons.bookmark)),
      findsOneWidget,
    );
  });

  testWidgets('закладка добавляет статью в избранное', (
    WidgetTester tester,
  ) async {
    final repository = ReferenceRepository(kReferenceItems);
    await _pumpHomeWithRepository(tester, repository);

    await tester.tap(find.widgetWithText(ListTile, 'ДНК'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(DetailScreen.favoriteButtonKey));
    await tester.pump();

    expect(repository.search('ДНК').single.isFavorite, isTrue);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'ДНК'), findsOneWidget);

    await tester.tap(find.byKey(HomeScreen.favoritesButtonKey));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ListTile, 'ДНК'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Фотосинтез'), findsNothing);
  });

  testWidgets('пустая форма не создаёт статью', (WidgetTester tester) async {
    final repository = ReferenceRepository(kReferenceItems);
    await _pumpHomeWithRepository(tester, repository);

    await tester.tap(find.byIcon(Icons.add_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pump();

    expect(find.text('Введите название статьи'), findsOneWidget);
    expect(find.text('Укажите категорию'), findsOneWidget);
    expect(find.text('Добавьте текст статьи'), findsOneWidget);
    expect(repository.getItems(), hasLength(kReferenceItems.length));
  });

  testWidgets('форма добавляет новую статью в список', (
    WidgetTester tester,
  ) async {
    final repository = ReferenceRepository(kReferenceItems);
    await _pumpHomeWithRepository(tester, repository);

    await tester.tap(find.byIcon(Icons.add_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ArticleEditorScreen.titleFieldKey),
      'Кванты',
    );
    await tester.enterText(
      find.byKey(ArticleEditorScreen.categoryFieldKey),
      'Физика',
    );
    await tester.enterText(
      find.byKey(ArticleEditorScreen.descriptionFieldKey),
      'Дискретные порции энергии.',
    );
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pumpAndSettle();

    expect(repository.getItems(), hasLength(kReferenceItems.length + 1));
    expect(repository.getItems().last.title, 'Кванты');

    await tester.enterText(find.byType(TextField), 'Кванты');
    await tester.pump();

    expect(find.widgetWithText(ListTile, 'Кванты'), findsOneWidget);
  });

  testWidgets('редактирование статьи из списка обновляет репозиторий', (
    WidgetTester tester,
  ) async {
    final repository = ReferenceRepository(kReferenceItems);
    await _pumpHomeWithRepository(tester, repository);

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ArticleEditorScreen.titleFieldKey),
      'Фотосинтез (обновлено)',
    );
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pumpAndSettle();

    expect(repository.getItems().first.title, 'Фотосинтез (обновлено)');
    expect(find.text('Фотосинтез (обновлено)'), findsOneWidget);
  });

  testWidgets('редактирование статьи с экрана чтения обновляет текст', (
    WidgetTester tester,
  ) async {
    final repository = ReferenceRepository(kReferenceItems);
    await _pumpHomeWithRepository(tester, repository);

    await tester.tap(find.widgetWithText(ListTile, 'ДНК'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ArticleEditorScreen.descriptionFieldKey),
      'Обновлённое описание ДНК.',
    );
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pumpAndSettle();

    expect(
      repository.search('ДНК').single.description,
      'Обновлённое описание ДНК.',
    );
    expect(
      find.descendant(
        of: find.byType(DetailScreen),
        matching: find.text('Обновлённое описание ДНК.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('избранное, правки и новые статьи переживают перезапуск', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = NotesStorage();
    final repository = ReferenceRepository(
      await storage.loadItems(),
      onItemsChanged: storage.saveItems,
    );
    await _pumpHomeWithRepository(tester, repository);

    final firstTile = find.widgetWithText(ListTile, 'Фотосинтез');
    await tester.tap(
      find.descendant(
        of: firstTile,
        matching: find.byIcon(Icons.bookmark_border),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ArticleEditorScreen.titleFieldKey),
      'Фотосинтез (v2)',
    );
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ArticleEditorScreen.titleFieldKey),
      'Новая заметка',
    );
    await tester.enterText(
      find.byKey(ArticleEditorScreen.categoryFieldKey),
      'Прочее',
    );
    await tester.enterText(
      find.byKey(ArticleEditorScreen.descriptionFieldKey),
      'Текст новой заметки.',
    );
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pumpAndSettle();

    final restored = await storage.loadItems();
    final restarted = ReferenceRepository(restored);
    final restoredFirst = restarted.getItems().first;

    expect(restoredFirst.title, 'Фотосинтез (v2)');
    expect(restoredFirst.isFavorite, isTrue);
    expect(restored.any((item) => item.title == 'Новая заметка'), isTrue);
  });

  testWidgets('новая статья сохраняется и восстанавливается из хранилища', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = NotesStorage();
    final repository = ReferenceRepository(
      kReferenceItems,
      onItemsChanged: storage.saveItems,
    );
    await _pumpHomeWithRepository(tester, repository);

    await tester.tap(find.byIcon(Icons.add_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(ArticleEditorScreen.titleFieldKey),
      'Кванты',
    );
    await tester.enterText(
      find.byKey(ArticleEditorScreen.categoryFieldKey),
      'Физика',
    );
    await tester.enterText(
      find.byKey(ArticleEditorScreen.descriptionFieldKey),
      'Дискретные порции энергии.',
    );
    await tester.tap(find.byKey(ArticleEditorScreen.saveButtonKey));
    await tester.pumpAndSettle();

    final restored = await storage.loadItems();

    expect(restored, hasLength(kReferenceItems.length + 1));
    expect(restored.last.title, 'Кванты');
    expect(restored.last.category, 'Физика');
  });
}
