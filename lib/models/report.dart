import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// reports/{id}: ilan, kullanıcı, hizmet ya da değerlendirme şikâyeti.
class Report {
  Report({
    required this.id,
    required this.reporterId,
    required this.targetType,
    required this.targetId,
    required this.targetTitle,
    required this.reason,
    required this.details,
    required this.status,
    this.handledBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String reporterId;
  final ReportTarget targetType;
  final String targetId;
  // Listede ne olduğunu göstermek için başlık/ad kopyası
  final String targetTitle;
  final ReportReason reason;
  final String details;
  final ReportStatus status;
  final String? handledBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Şikâyet edilen şeyin ekranı.
  String? get targetRoute => switch (targetType) {
        ReportTarget.listing => '/listings/$targetId',
        ReportTarget.user => '/users/$targetId',
        _ => null,
      };

  factory Report.fromMap(String id, Map<String, dynamic> map) {
    return Report(
      id: id,
      reporterId: map['reporterId'] as String? ?? '',
      targetType: ReportTarget.fromValue(map['targetType'] as String?),
      targetId: map['targetId'] as String? ?? '',
      targetTitle: map['targetTitle'] as String? ?? '',
      reason: ReportReason.fromValue(map['reason'] as String?),
      details: map['details'] as String? ?? '',
      status: ReportStatus.fromValue(map['status'] as String?),
      handledBy: map['handledBy'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
