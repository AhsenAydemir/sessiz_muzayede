import 'package:cloud_firestore/cloud_firestore.dart';

/// counter_offers/{id}: karşı teklif geçmişi. Değiştirilemez.
class CounterOffer {
  CounterOffer({
    required this.id,
    required this.bidId,
    required this.fromUid,
    required this.toUid,
    required this.credits,
    required this.message,
    this.listingId,
    this.createdAt,
  });

  final String id;
  final String bidId;
  final String? listingId;
  final String fromUid;
  final String toUid;
  final int credits;
  final String message;
  final DateTime? createdAt;

  factory CounterOffer.fromMap(String id, Map<String, dynamic> map) {
    return CounterOffer(
      id: id,
      bidId: map['bidId'] as String? ?? '',
      listingId: map['listingId'] as String?,
      fromUid: map['fromUid'] as String? ?? '',
      toUid: map['toUid'] as String? ?? '',
      credits: (map['credits'] as num?)?.toInt() ?? 1,
      message: map['message'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bidId': bidId,
      'listingId': listingId,
      'fromUid': fromUid,
      'toUid': toUid,
      'credits': credits,
      'message': message,
    };
  }
}
