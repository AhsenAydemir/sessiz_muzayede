import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// disputes/{agreementId}: "Sorun var" ile açılan uyuşmazlık.
/// Kredi karar verilene kadar bloke kalır.
class Dispute {
  Dispute({
    required this.id,
    required this.agreementId,
    required this.title,
    required this.openedBy,
    required this.againstUid,
    required this.participants,
    required this.credits,
    required this.reason,
    required this.details,
    required this.status,
    this.moderatorNote,
    this.reviewedBy,
    this.resolvedBy,
    this.resolutionNote,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String agreementId;
  final String title;
  final String openedBy;
  final String againstUid;
  final List<String> participants;
  final int credits;
  final DisputeReason reason;
  final String details;
  final DisputeStatus status;
  final String? moderatorNote;
  final String? reviewedBy;
  final String? resolvedBy;
  final String? resolutionNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isResolved =>
      status == DisputeStatus.resolvedRefund || status == DisputeStatus.resolvedTransfer;

  factory Dispute.fromMap(String id, Map<String, dynamic> map) {
    DateTime? ts(String key) => (map[key] as Timestamp?)?.toDate();
    return Dispute(
      id: id,
      agreementId: map['agreementId'] as String? ?? id,
      title: map['title'] as String? ?? '',
      openedBy: map['openedBy'] as String? ?? '',
      againstUid: map['againstUid'] as String? ?? '',
      participants: List<String>.from(map['participants'] as List? ?? const []),
      credits: (map['credits'] as num?)?.toInt() ?? 0,
      reason: DisputeReason.fromValue(map['reason'] as String?),
      details: map['details'] as String? ?? '',
      status: DisputeStatus.fromValue(map['status'] as String?),
      moderatorNote: map['moderatorNote'] as String?,
      reviewedBy: map['reviewedBy'] as String?,
      resolvedBy: map['resolvedBy'] as String?,
      resolutionNote: map['resolutionNote'] as String?,
      createdAt: ts('createdAt'),
      updatedAt: ts('updatedAt'),
    );
  }
}
