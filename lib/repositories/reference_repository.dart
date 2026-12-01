import '../models/reference_item.dart';

class ReferenceRepository {
  ReferenceRepository(Iterable<ReferenceItem> items, {this.onItemsChanged})
    : _items = List<ReferenceItem>.from(items);

  static const String allCategories = 'Все';
  static const String favoritesCategory = 'Избранное';

  final List<ReferenceItem> _items;
  final Future<void> Function(List<ReferenceItem>)? onItemsChanged;
  Future<void> _pendingSave = Future<void>.value();

  List<ReferenceItem> getItems() => List<ReferenceItem>.unmodifiable(_items);

  Future<void> get pendingSave => _pendingSave;

  List<ReferenceItem> getFavorites() =>
      List<ReferenceItem>.unmodifiable(_items.where((item) => item.isFavorite));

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

  int nextId() =>
      _items.fold<int>(
        0,
        (current, item) => item.id > current ? item.id : current,
      ) +
      1;

  void addItem(ReferenceItem item) {
    _items.add(item);
    _notifyChanged();
  }

  void updateItem(ReferenceItem item) {
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index == -1) {
      _items.add(item);
    } else {
      _items[index] = item;
    }
    _notifyChanged();
  }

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
}
