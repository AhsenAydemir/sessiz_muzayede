import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// agreements/{bidId}: kabul edilen teklifle oluşan anlaşma.
/// Kredi kabulde ödeyenin (requester) cüzdanında bloke edilir.
class Agreement {
  Agreement({
    required this.id,
    required this.type,
    required this.bidId,
    required this.title,
    required this.requesterId,
    required this.providerId,
    required this.requesterName,
    required this.providerName,
    required this.credits,
    required this.status,
    this.listingId,
    this.serviceId,
    this.requesterApproved = false,
    this.providerApproved = false,
    this.cancelledBy,
    this.cancelReason,
    this.meetingType,
    this.meetingLink,
    this.meetingPlace,
    this.meetingGeo,
    this.meetingAt,
    this.requesterReady = false,
    this.providerReady = false,
    this.sessionStartedAt,
    this.deliveredAt,
    this.completedAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final BidType type;
  final String bidId;
  final String? listingId;
  final String? serviceId;
  final String title;
  // Ödeyen (hizmet alan)
  final String requesterId;
  // Hizmet veren
  final String providerId;
  final String requesterName;
  final String providerName;
  final int credits;
  final AgreementStatus status;
  final bool requesterApproved;
  final bool providerApproved;
  final String? cancelledBy;
  final String? cancelReason;
  final MeetingType? meetingType;
  final String? meetingLink;
  final String? meetingPlace;
  // Yüz yüze: haritada seçilen buluşma noktası (14. tur). Eski görüşmelerde
  // bunun yerine meetingLink'te Haritalar bağlantısı olabilir.
  final GeoPoint? meetingGeo;
  final DateTime? meetingAt;
  final bool requesterReady;
  final bool providerReady;
  final DateTime? sessionStartedAt;
  final DateTime? deliveredAt;
  final DateTime? completedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  List<String> get participants => [requesterId, providerId];

  /// Her ders sabit 1 saat; kredi miktarını teklifler belirler (8. tur).
  static const Duration lessonLength = Duration(hours: 1);
  Duration get sessionLength => lessonLength;

  /// Görüşme bitiş anı (başlamadıysa null).
  DateTime? get sessionEndsAt => sessionStartedAt?.add(sessionLength);

  /// Süresi dolmuş ama hâlâ "görüşmede" görünen anlaşma.
  bool get isSessionOver =>
      status == AgreementStatus.inSession &&
      sessionEndsAt != null &&
      !DateTime.now().isBefore(sessionEndsAt!);

  /// Devam eden (henüz bitmemiş) anlaşma mı?
  bool get isOngoing =>
      status != AgreementStatus.completed && status != AgreementStatus.cancelled;

  bool isRequester(String uid) => uid == requesterId;
  String otherId(String uid) => uid == requesterId ? providerId : requesterId;
  String otherName(String uid) => uid == requesterId ? providerName : requesterName;
  String nameOf(String uid) => uid == requesterId ? requesterName : providerName;
  bool isReady(String uid) => uid == requesterId ? requesterReady : providerReady;

  /// Firestore'daki kendi "hazır" alanının adı.
  static String readyField(bool isRequester) =>
      isRequester ? 'requesterReady' : 'providerReady';

  factory Agreement.fromMap(String id, Map<String, dynamic> map) {
    DateTime? ts(String key) => (map[key] as Timestamp?)?.toDate();
    return Agreement(
      id: id,
      type: BidType.fromValue(map['type'] as String?),
      bidId: map['bidId'] as String? ?? id,
      listingId: map['listingId'] as String?,
      serviceId: map['serviceId'] as String?,
      title: map['title'] as String? ?? '',
      requesterId: map['requesterId'] as String? ?? '',
      providerId: map['providerId'] as String? ?? '',
      requesterName: map['requesterName'] as String? ?? '',
      providerName: map['providerName'] as String? ?? '',
      credits: (map['credits'] as num?)?.toInt() ?? 1,
      status: AgreementStatus.fromValue(map['status'] as String?),
      requesterApproved: map['requesterApproved'] as bool? ?? false,
      providerApproved: map['providerApproved'] as bool? ?? false,
      cancelledBy: map['cancelledBy'] as String?,
      cancelReason: map['cancelReason'] as String?,
      meetingType: MeetingType.fromValue(map['meetingType'] as String?),
      meetingLink: map['meetingLink'] as String?,
      meetingPlace: map['meetingPlace'] as String?,
      meetingGeo: map['meetingGeo'] as GeoPoint?,
      meetingAt: ts('meetingAt'),
      requesterReady: map['requesterReady'] as bool? ?? false,
      providerReady: map['providerReady'] as bool? ?? false,
      sessionStartedAt: ts('sessionStartedAt'),
      deliveredAt: ts('deliveredAt'),
      completedAt: ts('completedAt'),
      createdAt: ts('createdAt'),
      updatedAt: ts('updatedAt'),
    );
  }
}
