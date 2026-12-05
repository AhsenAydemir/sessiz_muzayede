import 'package:cloud_firestore/cloud_firestore.dart';

/// services/{id}: kullanıcının profilinde sunduğu hizmet.
class ServiceOffer {
  ServiceOffer({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.skillId,
    required this.credits,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String ownerName;
  final String title;
  final String description;
  final String categoryId;
  final String skillId;
  // 1 kredi = 1 saat
  final int credits;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ServiceOffer.fromMap(String id, Map<String, dynamic> map) {
    return ServiceOffer(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      skillId: map['skillId'] as String? ?? '',
      credits: (map['credits'] as num?)?.toInt() ?? 1,
      isActive: map['isActive'] as bool? ?? true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'ownerName': ownerName,
      'title': title,
      'description': description,
      'categoryId': categoryId,
      'skillId': skillId,
      'credits': credits,
      'isActive': isActive,
    };
  }
}
