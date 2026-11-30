import 'package:flutter_test/flutter_test.dart';
import 'package:lab7_electronic_reference/data/reference_data.dart';
import 'package:lab7_electronic_reference/main.dart';
import 'package:lab7_electronic_reference/repositories/reference_repository.dart';
import 'package:lab7_electronic_reference/screens/detail_screen.dart';
import 'package:lab7_electronic_reference/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: HomeScreen(repository: ReferenceRepository(kReferenceItems)),
    ),
  );
}

void main() {
  testWidgets('ReferenceApp открывает справочник', (WidgetTester tester) async {
    await tester.pumpWidget(const ReferenceApp());

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Электронный справочник'), findsOneWidget);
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

  testWidgets('переключатель меняет тему с тёмной на светлую', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ReferenceApp());

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.dark,
    );
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).brightness,
      Brightness.light,
    );
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
