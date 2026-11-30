import '../models/reference_item.dart';

class ReferenceRepository {
  const ReferenceRepository(this._items);

  static const String allCategories = 'Все';

  final List<ReferenceItem> _items;

  List<ReferenceItem> getItems() => List<ReferenceItem>.unmodifiable(_items);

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

  List<String> getCategories() {
    final categories = _items.map((item) => item.category).toSet().toList()
      ..sort();
    return List<String>.unmodifiable(categories);
  }

  List<ReferenceItem> filter({String? category, String query = ''}) {
    final results = search(query);
    if (category == null || category.isEmpty || category == allCategories) {
      return results;
    }

    return results.where((item) => item.category == category).toList();
  }
}
