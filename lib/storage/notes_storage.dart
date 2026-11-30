import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/reference_data.dart';
import '../models/reference_item.dart';

class NotesStorage {
  static const String notesKey = 'reference_items_json';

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

  Future<void> saveItems(Iterable<ReferenceItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(notesKey, encoded);
  }
}
