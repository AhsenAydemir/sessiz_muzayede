import 'package:cloud_firestore/cloud_firestore.dart';

/// categories/{id}: beceri kategorisi. (Flutter'ın Category anotasyonuyla çakışmasın diye SkillCategory)
/// (Yazılım, Dil, Müzik...).
class SkillCategory {
  SkillCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.order,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  final String name;
  // CategoryIcons anahtarı
  final String icon;
  final int order;
  final bool isActive;
  final DateTime? createdAt;

  factory SkillCategory.fromMap(String id, Map<String, dynamic> map) {
    return SkillCategory(
      id: id,
      name: map['name'] as String? ?? '',
      icon: map['icon'] as String? ?? 'other',
      order: (map['order'] as num?)?.toInt() ?? 0,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'icon': icon, 'order': order, 'isActive': isActive};
  }
}
