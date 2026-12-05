import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';

/// credit_transactions/{txId} belgesi. Değiştirilemez.
class CreditTransaction {
  CreditTransaction({
    required this.id,
    required this.type,
    required this.amount,
    this.fromUid,
    this.toUid,
    this.agreementId,
    this.participants = const [],
    this.description = '',
    required this.createdBy,
    this.createdAt,
  });

  final String id;
  final TxType type;
  final int amount;
  final String? fromUid;
  final String? toUid;
  final String? agreementId;
  final List<String> participants;
  final String description;
  final String createdBy;
  final DateTime? createdAt;

  factory CreditTransaction.fromMap(String id, Map<String, dynamic> map) {
    return CreditTransaction(
      id: id,
      type: TxType.fromValue(map['type'] as String?),
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      fromUid: map['fromUid'] as String?,
      toUid: map['toUid'] as String?,
      agreementId: map['agreementId'] as String?,
      participants: List<String>.from(map['participants'] as List? ?? const []),
      description: map['description'] as String? ?? '',
      createdBy: map['createdBy'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.value,
      'amount': amount,
      'fromUid': fromUid,
      'toUid': toUid,
      'agreementId': agreementId,
      'participants': participants,
      'description': description,
      'createdBy': createdBy,
    };
  }
}
