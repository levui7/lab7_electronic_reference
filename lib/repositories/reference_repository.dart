import 'dart:async';

import '../models/reference_item.dart';

class ReferenceRepository {
  ReferenceRepository(Iterable<ReferenceItem> items, {this.onItemsChanged})
    : _items = List<ReferenceItem>.from(items);

  static const String allCategories = 'Все';

  final List<ReferenceItem> _items;
  final Future<void> Function(List<ReferenceItem>)? onItemsChanged;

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

  void _notifyChanged() {
    final callback = onItemsChanged;
    if (callback != null) {
      unawaited(callback(List<ReferenceItem>.unmodifiable(_items)));
    }
  }
}
