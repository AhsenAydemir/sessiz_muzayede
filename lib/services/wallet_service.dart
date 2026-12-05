import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/wallet.dart';

/// wallets okuma. Kredi hareketleri Aşama 6'da eklenir.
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
}
