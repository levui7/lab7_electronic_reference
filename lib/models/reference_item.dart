class ReferenceItem {
  const ReferenceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
  });

  final int id;
  final String title;
  final String category;
  final String description;

  ReferenceItem copyWith({
    int? id,
    String? title,
    String? category,
    String? description,
  }) {
    return ReferenceItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
    );
  }

  factory ReferenceItem.fromJson(Map<String, dynamic> json) {
    return ReferenceItem(
      id: json['id'] as int,
      title: json['title'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'category': category,
    'description': description,
  };
}
