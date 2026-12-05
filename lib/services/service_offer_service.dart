import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/service_offer.dart';
import 'firebase_error_mapper.dart';

/// services koleksiyonu: kullanıcının sunduğu hizmetler (CRUD).
class ServiceOfferService {
  ServiceOfferService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _services =>
      _db.collection(FirestoreCollections.services);

  // Tek alanlı sorgu + istemcide sıralama (bileşik indeks gerekmez)
  Stream<List<ServiceOffer>> watchServicesOf(String uid) {
    return _services.where('ownerId', isEqualTo: uid).snapshots().map((snap) {
      final list =
          snap.docs.map((d) => ServiceOffer.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Future<ServiceOffer?> fetchService(String id) async {
    try {
      final snap = await _services.doc(id).get();
      final data = snap.data();
      return data == null ? null : ServiceOffer.fromMap(snap.id, data);
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> createService({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int credits,
  }) async {
    try {
      final now = FieldValue.serverTimestamp();
      await _services.add({
        'ownerId': ownerId,
        'ownerName': ownerName,
        'title': title.trim(),
        'description': description.trim(),
        'categoryId': categoryId,
        'skillId': skillId,
        'credits': credits,
        'isActive': true,
        'createdAt': now,
        'updatedAt': now,
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> updateService({
    required String id,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int credits,
    required bool isActive,
  }) async {
    try {
      await _services.doc(id).update({
        'ownerName': ownerName,
        'title': title.trim(),
        'description': description.trim(),
        'categoryId': categoryId,
        'skillId': skillId,
        'credits': credits,
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> setActive(String id, bool isActive) async {
    try {
      await _services.doc(id).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> deleteService(String id) async {
    try {
      await _services.doc(id).delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
