class DepartmentModel {
  final String id;
  final String categoryId;
  final String name;
  final bool enabled;
  final int priority;
  DepartmentModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.enabled,
    required this.priority,
  });

  factory DepartmentModel.fromMap(Map<String, dynamic> map, String documentId) {
    return DepartmentModel(
      id: documentId,
      categoryId: map['categoryId'] ?? '',
      name: map['name'] ?? '',
      enabled: map['enabled'] ?? true,
      priority: map['priority'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'name': name,
      'enabled': enabled,
      'priority': priority,
    };
  }
}
