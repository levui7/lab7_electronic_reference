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

  test('addItem добавляет статью и увеличивает следующий id', () {
    final localRepository = ReferenceRepository(items);
    expect(localRepository.nextId(), 4);

    localRepository.addItem(
      const ReferenceItem(
        id: 4,
        title: 'Кванты',
        category: 'Физика',
        description: 'Дискретные порции энергии.',
      ),
    );

    expect(localRepository.getItems(), hasLength(4));
    expect(localRepository.getItems().last.title, 'Кванты');
    expect(localRepository.nextId(), 5);
    expect(localRepository.getCategories(), contains('Физика'));
  });

  test('updateItem заменяет статью с тем же id', () {
    final localRepository = ReferenceRepository(items);
    localRepository.updateItem(
      const ReferenceItem(
        id: 2,
        title: 'ДНК и РНК',
        category: 'Биология',
        description: 'Обновлённое описание.',
      ),
    );

    expect(localRepository.getItems(), hasLength(3));
    expect(
      localRepository.search('ДНК и РНК').single.description,
      'Обновлённое описание.',
    );
    expect(localRepository.search('Молекула наследственности.'), isEmpty);
  });

  test('toggleFavorite добавляет и убирает статью из избранного', () {
    final localRepository = ReferenceRepository(items);
    expect(localRepository.getFavorites(), isEmpty);

    localRepository.toggleFavorite(2);
    expect(localRepository.getFavorites().single.title, 'ДНК');
    expect(localRepository.filter(favoritesOnly: true).single.id, 2);

    localRepository.toggleFavorite(2);
    expect(localRepository.getFavorites(), isEmpty);
    expect(localRepository.filter(favoritesOnly: true), isEmpty);
  });

  test('addItem и updateItem вызывают сохранение списка', () async {
    final snapshots = <List<ReferenceItem>>[];
    final repository = ReferenceRepository(
      items,
      onItemsChanged: (snapshot) async {
        snapshots.add(snapshot);
      },
    );

    repository.addItem(
      const ReferenceItem(
        id: 4,
        title: 'Кванты',
        category: 'Физика',
        description: 'Дискретные порции энергии.',
      ),
    );
    repository.updateItem(
      const ReferenceItem(
        id: 1,
        title: 'Фотосинтез (обновлено)',
        category: 'Биология',
        description: 'Обновлённое описание.',
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(snapshots, hasLength(2));
    expect(snapshots.last, hasLength(4));
    expect(snapshots.last.first.title, 'Фотосинтез (обновлено)');
  });
}
