import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';

/// users koleksiyonu işlemleri.
class UserService {
  UserService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // Belge yoksa varsayılan rol "user"
  Future<UserRole> fetchRole(String uid) async {
    final snap = await _db.collection(FirestoreCollections.users).doc(uid).get();
    return UserRole.fromValue(snap.data()?['role'] as String?);
  }
}
