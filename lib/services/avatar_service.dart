import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import 'firebase_error_mapper.dart';

/// avatars/{uid}: profil fotoğrafı. Firebase Storage ücretsiz planda
/// açılmadığı için fotoğraf 800 px'e küçültülüp (kalite 65) base64 olarak saklanır.
class AvatarService {
  AvatarService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  // Firestore belge sınırı 1 MB; küçültülmüş fotoğraf genelde 20-40 KB
  static const int maxBytes = 150 * 1024;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(FirestoreCollections.avatars).doc(uid);

  /// Fotoğraf yoksa null.
  Future<Uint8List?> fetch(String uid) async {
    try {
      final snap = await _doc(uid).get();
      final data = snap.data()?['data'] as String?;
      return data == null ? null : base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String uid, Uint8List bytes) async {
    try {
      await _doc(uid).set({
        'data': base64Encode(bytes),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> remove(String uid) async {
    try {
      await _doc(uid).delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
