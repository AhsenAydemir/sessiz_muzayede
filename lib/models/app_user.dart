import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// users/{uid} belgesi.
class AppUser {
  AppUser({
    required this.id,
    required this.displayName,
    required this.email,
    this.bio = '',
    this.city = '',
    this.skillIds = const [],
    this.role = UserRole.user,
    this.isBanned = false,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String displayName;
  final String email;
  final String bio;
  final String city;
  // Profilde etiket olarak görünen beceriler (katalogdaki skills id'leri).
  // Kayıtta yoktur; Profili düzenle'de eklenir.
  final List<String> skillIds;
  final UserRole role;
  final bool isBanned;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AppUser.fromMap(String id, Map<String, dynamic> map) {
    return AppUser(
      id: id,
      displayName: map['displayName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      bio: map['bio'] as String? ?? '',
      city: map['city'] as String? ?? '',
      skillIds: (map['skillIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      role: UserRole.fromValue(map['role'] as String?),
      isBanned: map['isBanned'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Zaman alanları servis katmanında serverTimestamp ile eklenir
  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'bio': bio,
      'city': city,
      'role': role.value,
      'isBanned': isBanned,
    };
  }
}
