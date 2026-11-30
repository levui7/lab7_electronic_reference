import 'package:flutter_test/flutter_test.dart';
import 'package:lab7_electronic_reference/models/reference_item.dart';
import 'package:lab7_electronic_reference/repositories/reference_repository.dart';

void main() {
  const List<ReferenceItem> items = <ReferenceItem>[
    ReferenceItem(
      id: 1,
      title: 'Фотосинтез',
      category: 'Биология',
      description: 'Растения превращают свет в энергию.',
    ),
    ReferenceItem(
      id: 2,
      title: 'ДНК',
      category: 'Биология',
      description: 'Молекула наследственности.',
    ),
    ReferenceItem(
      id: 3,
      title: 'Вулканы',
      category: 'География',
      description: 'Выход магмы на поверхность.',
    ),
  ];

  final repository = ReferenceRepository(items);

  test('getItems возвращает все статьи', () {
    expect(repository.getItems(), hasLength(3));
  });

  test('search ищет по названию без учёта регистра', () {
    expect(repository.search('фотосинтез').single.title, 'Фотосинтез');
  });

  test('search ищет по тексту статьи', () {
    expect(repository.search('магмы').single.title, 'Вулканы');
  });

  test('search с пустым запросом возвращает всё', () {
    expect(repository.search('   '), hasLength(3));
  });

  test('search возвращает пустой список при отсутствии совпадений', () {
    expect(repository.search('неизвестно'), isEmpty);
  });

  test('filter учитывает категорию и поиск одновременно', () {
    expect(repository.filter(category: 'Биология'), hasLength(2));
    expect(repository.filter(category: 'Биология', query: 'ДНК').single.id, 2);
    expect(
      repository.filter(category: ReferenceRepository.allCategories),
      hasLength(3),
    );
  });

  test('getCategories возвращает уникальные категории', () {
    expect(repository.getCategories(), <String>['Биология', 'География']);
  });
}
