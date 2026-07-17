class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final String icon;
  final DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.icon,
    required this.createdAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      name: map['name'] as String,
      icon: (map['icon'] as String?) ?? 'category',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertMap({required String userId}) {
    return {
      'user_id': userId,
      'name': name,
      'icon': icon,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'icon': icon,
    };
  }

  CategoryModel copyWith({String? name, String? icon}) {
    return CategoryModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      createdAt: createdAt,
    );
  }
}
