import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// bids/{id}: öğretenin ilanına verilen kapalı kredi teklifi (8. tur).
/// requester = ödeyen (teklifi gönderen öğrenci), provider = hizmeti veren
/// (ilan sahibi öğretmen). serviceId her zaman null (eski kayıtlarla uyum).
class Bid {
  Bid({
    required this.id,
    required this.type,
    required this.title,
    required this.requesterId,
    required this.providerId,
    required this.requesterName,
    required this.providerName,
    required this.createdBy,
    required this.credits,
    required this.message,
    required this.status,
    this.listingId,
    this.serviceId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final BidType type;
  final String? listingId;
  final String? serviceId;
  // İlan ya da hizmet başlığının kopyası
  final String title;
  final String requesterId;
  final String providerId;
  final String requesterName;
  final String providerName;
  // Teklifi gönderen: listing → provider, direct → requester
  final String createdBy;
  final int credits;
  final String message;
  final BidStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// id = {ilan}_{teklif veren}: ilan başına kişi başı 1 teklif.
  static String listingBidId(String listingId, String bidderId) =>
      '${listingId}_$bidderId';

  /// Teklifi alan (yanıtlayan) taraf.
  String get receiverId => createdBy == providerId ? requesterId : providerId;

  /// Karşı taraf adı (bakan kullanıcıya göre).
  String otherName(String uid) => uid == requesterId ? providerName : requesterName;
  String otherId(String uid) => uid == requesterId ? providerId : requesterId;

  /// Yanıt bekleyen (aktif) teklif mi?
  bool get isActive => status == BidStatus.pending;

  factory Bid.fromMap(String id, Map<String, dynamic> map) {
    return Bid(
      id: id,
      type: BidType.fromValue(map['type'] as String?),
      listingId: map['listingId'] as String?,
      serviceId: map['serviceId'] as String?,
      title: map['title'] as String? ?? '',
      requesterId: map['requesterId'] as String? ?? '',
      providerId: map['providerId'] as String? ?? '',
      requesterName: map['requesterName'] as String? ?? '',
      providerName: map['providerName'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      credits: (map['credits'] as num?)?.toInt() ?? 1,
      message: map['message'] as String? ?? '',
      status: BidStatus.fromValue(map['status'] as String?),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.value,
      'listingId': listingId,
      'serviceId': serviceId,
      'title': title,
      'requesterId': requesterId,
      'providerId': providerId,
      'requesterName': requesterName,
      'providerName': providerName,
      'createdBy': createdBy,
      'credits': credits,
      'message': message,
      'status': status.value,
    };
  }
}
