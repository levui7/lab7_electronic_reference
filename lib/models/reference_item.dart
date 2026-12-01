class ReferenceItem {
  const ReferenceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.isFavorite = false,
  });

  final int id;
  final String title;
  final String category;
  final String description;
  final bool isFavorite;

  ReferenceItem copyWith({
    int? id,
    String? title,
    String? category,
    String? description,
    bool? isFavorite,
  }) {
    return ReferenceItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  factory ReferenceItem.fromJson(Map<String, dynamic> json) {
    return ReferenceItem(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'category': category,
    'description': description,
    'isFavorite': isFavorite,
  };
}
