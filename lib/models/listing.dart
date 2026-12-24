import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// listings/{id}: öğretenin ilanı ("Ne öğretiyorsun?"). Öğrenmek isteyenler
/// kapalı kredi teklifi verir; sahibi bir teklifi seçer (8. tur).
class Listing {
  Listing({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.skillId,
    required this.minCredits,
    required this.expiresAt,
    this.status = ListingStatus.open,
    this.isHidden = false,
    this.agreementId,
    this.bidCount = 0,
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
  // 1 saatlik ders için kabul edilen en az kredi; teklif bunun altında olamaz
  final int minCredits;
  final DateTime expiresAt;
  final ListingStatus status;
  final bool isHidden;
  final String? agreementId;
  // Kaç kişi teklif verdi (miktarlar gizli; 13. tur). Kişi başı bir kez artar.
  final int bidCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Durumu "açık" ama bitiş tarihi geçmiş.
  bool get isPastDeadline =>
      status == ListingStatus.open && expiresAt.isBefore(DateTime.now());

  /// Teklif alabilir mi?
  bool get isOpenNow => status == ListingStatus.open && !isPastDeadline && !isHidden;

  /// Sahibi silebilir mi? (rules ile aynı koşul)
  bool get canDelete =>
      (status == ListingStatus.cancelled || status == ListingStatus.expired) &&
      agreementId == null;

  factory Listing.fromMap(String id, Map<String, dynamic> map) {
    return Listing(
      id: id,
      ownerId: map['ownerId'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      categoryId: map['categoryId'] as String? ?? '',
      skillId: map['skillId'] as String? ?? '',
      minCredits: (map['minCredits'] as num?)?.toInt() ?? 1,
      expiresAt: (map['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: ListingStatus.fromValue(map['status'] as String?),
      isHidden: map['isHidden'] as bool? ?? false,
      agreementId: map['agreementId'] as String?,
      bidCount: (map['bidCount'] as num?)?.toInt() ?? 0,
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
      'minCredits': minCredits,
      'expiresAt': Timestamp.fromDate(expiresAt),
      'status': status.value,
      'isHidden': isHidden,
      'agreementId': agreementId,
    };
  }
}
