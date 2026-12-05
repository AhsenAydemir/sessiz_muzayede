import 'package:cloud_firestore/cloud_firestore.dart';

/// skills/{id}: bir kategoriye bağlı beceri (Flutter, Gitar...).
class Skill {
  Skill({
    required this.id,
    required this.name,
    required this.categoryId,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String name;
  final String categoryId;
  final bool isActive;
  final DateTime? createdAt;

  factory Skill.fromMap(String id, Map<String, dynamic> map) {
    return Skill(
      id: id,
      name: map['name'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'categoryId': categoryId, 'isActive': isActive};
  }
}
