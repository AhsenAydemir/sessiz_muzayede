import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/credit_transaction.dart';
import '../models/wallet.dart';

/// wallets ve credit_transactions okuma. Yazma, anlaşma işlemlerinin
/// transaction'larında yapılır (agreement_service.dart).
class WalletService {
  WalletService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // Cüzdan henüz yoksa null yayar
  Stream<Wallet?> watchWallet(String uid) {
    return _db
        .collection(FirestoreCollections.wallets)
        .doc(uid)
        .snapshots()
        .map((snap) {
      final data = snap.data();
      return data == null ? null : Wallet.fromMap(snap.id, data);
    });
  }

  /// Benimle ilgili kredi hareketleri (yeniden eskiye). Karşı tarafın
  /// blokesi gibi bana dokunmayan hareketler ayıklanır.
  Stream<List<CreditTransaction>> watchTransactions(String uid) {
    return _db
        .collection(FirestoreCollections.creditTransactions)
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => CreditTransaction.fromMap(d.id, d.data()))
          .where((t) => t.fromUid == uid || t.toUid == uid)
          .toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }
}
