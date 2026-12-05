import 'package:cloud_firestore/cloud_firestore.dart';

/// user_skills/{uid}_{skillId}: kullanıcının sahip olduğu beceri ve seviyesi.
class UserSkill {
  UserSkill({
    required this.id,
    required this.uid,
    required this.skillId,
    required this.skillName,
    required this.categoryId,
    required this.level,
    this.createdAt,
  });

  final String id;
  final String uid;
  final String skillId;
  final String skillName;
  final String categoryId;
  // 1 Başlangıç, 2 Orta, 3 Uzman
  final int level;
  final DateTime? createdAt;

  static const Map<int, String> levelLabels = {
    1: 'Başlangıç',
    2: 'Orta',
    3: 'Uzman',
  };

  String get levelLabel => levelLabels[level] ?? 'Başlangıç';

  static String docId(String uid, String skillId) => '${uid}_$skillId';

  factory UserSkill.fromMap(String id, Map<String, dynamic> map) {
    return UserSkill(
      id: id,
      uid: map['uid'] as String? ?? '',
      skillId: map['skillId'] as String? ?? '',
      skillName: map['skillName'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      level: (map['level'] as num?)?.toInt() ?? 1,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'skillId': skillId,
      'skillName': skillName,
      'categoryId': categoryId,
      'level': level,
    };
  }
}
