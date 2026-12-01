import 'package:flutter_test/flutter_test.dart';
import 'package:lab7_electronic_reference/data/reference_data.dart';
import 'package:lab7_electronic_reference/models/reference_item.dart';
import 'package:lab7_electronic_reference/storage/notes_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('loadItems возвращает стартовые статьи, если сохранения нет', () async {
    final items = await NotesStorage().loadItems();

    expect(items, hasLength(kReferenceItems.length));
    expect(items.first.title, kReferenceItems.first.title);
  });

  test('saveItems сохраняет добавленную статью между запусками', () async {
    final items = List<ReferenceItem>.from(kReferenceItems)
      ..add(
        const ReferenceItem(
          id: 99,
          title: 'Кванты',
          category: 'Физика',
          description: 'Дискретные порции энергии.',
        ),
      );

    await NotesStorage().saveItems(items);
    final restored = await NotesStorage().loadItems();

    expect(restored, hasLength(items.length));
    expect(restored.last.title, 'Кванты');
    expect(restored.last.category, 'Физика');
  });

  test('saveItems сохраняет отметку избранного', () async {
    final items = <ReferenceItem>[
      kReferenceItems.first.copyWith(isFavorite: true),
    ];

    await NotesStorage().saveItems(items);
    final restored = await NotesStorage().loadItems();

    expect(restored.single.isFavorite, isTrue);
  });

  test(
    'loadItems возвращает стартовые статьи при повреждённых данных',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        NotesStorage.notesKey: '{не json',
      });

      final restored = await NotesStorage().loadItems();

      expect(restored, hasLength(kReferenceItems.length));
    },
  );
}
