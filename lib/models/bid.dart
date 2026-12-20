import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// bids/{id}: ilana verilen teklif. requester = ödeyen (ilan sahibi),
/// provider = hizmeti veren (teklifi gönderen). serviceId her zaman null
/// (doğrudan talep 7. turda kaldırıldı; alan eski kayıtlarla uyum için).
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
    this.counterCredits,
    this.counterMessage,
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
  final int? counterCredits;
  final String? counterMessage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// İlan teklifinin id'si: ilan başına kişi başı tek teklif.
  static String listingBidId(String listingId, String providerId) =>
      '${listingId}_$providerId';

  /// Teklifi alan (yanıtlayan) taraf.
  String get receiverId => createdBy == providerId ? requesterId : providerId;

  /// Karşı taraf adı (bakan kullanıcıya göre).
  String otherName(String uid) => uid == requesterId ? providerName : requesterName;
  String otherId(String uid) => uid == requesterId ? providerId : requesterId;

  /// Yanıt bekleyen (aktif) teklif mi?
  bool get isActive => status == BidStatus.pending || status == BidStatus.countered;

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
      counterCredits: (map['counterCredits'] as num?)?.toInt(),
      counterMessage: map['counterMessage'] as String?,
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
      'counterCredits': counterCredits,
      'counterMessage': counterMessage,
    };
  }
}
