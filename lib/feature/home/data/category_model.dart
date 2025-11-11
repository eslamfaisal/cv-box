class CategoryModel {
  final String id;
  final String name;
  final String image;
  final int priority;
  final bool enabled;

  CategoryModel({
    required this.id,
    required this.name,
    required this.image,
    required this.priority,
    required this.enabled,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String documentId) {
    return CategoryModel(
      id: documentId,
      name: map['name'] ?? '',
      image: map['image'] ?? '',
      priority: map['priority'] ?? 1,
      enabled: map['enabled'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'image': image,
      'priority': priority,
      'enabled': enabled,
    };
  }
}