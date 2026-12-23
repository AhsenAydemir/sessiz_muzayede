import 'package:cloud_firestore/cloud_firestore.dart';

/// wallets/{uid} belgesi. Kredi uygulamanın para birimidir (her ders 1 saat;
/// kaç kredi olduğunu teklifler belirler).
class Wallet {
  Wallet({
    required this.uid,
    required this.balance,
    required this.blocked,
    this.lastTxId,
    this.updatedAt,
  });

  final String uid;
  // Harcanabilir kredi
  final int balance;
  // Anlaşmalarda tutulan kredi
  final int blocked;
  final String? lastTxId;
  final DateTime? updatedAt;

  int get total => balance + blocked;

  factory Wallet.fromMap(String id, Map<String, dynamic> map) {
    return Wallet(
      uid: id,
      balance: (map['balance'] as num?)?.toInt() ?? 0,
      blocked: (map['blocked'] as num?)?.toInt() ?? 0,
      lastTxId: map['lastTxId'] as String?,
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'balance': balance,
      'blocked': blocked,
      'lastTxId': lastTxId,
    };
  }
}
