import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../models/favorite.dart';
import '../models/listing.dart';
import 'firebase_error_mapper.dart';

/// listings ve favorites koleksiyonları.
class ListingService {
  ListingService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection(FirestoreCollections.listings);
  CollectionReference<Map<String, dynamic>> get _favorites =>
      _db.collection(FirestoreCollections.favorites);
  CollectionReference<Map<String, dynamic>> get _adminLogs =>
      _db.collection(FirestoreCollections.adminLogs);

  List<Listing> _sortedNewestFirst(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = snap.docs.map((d) => Listing.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => (b.createdAt ?? DateTime.now())
        .compareTo(a.createdAt ?? DateTime.now()));
    return list;
  }

  // ---------- Okuma ----------

  /// Açık ve gizlenmemiş ilanlar. İki eşitlik filtresi rules'un okuma
  /// koşulunu garanti eder; bileşik indeks gerekmez (sıralama istemcide).
  Stream<List<Listing>> watchOpenListings() {
    return _listings
        .where('status', isEqualTo: ListingStatus.open.value)
        .where('isHidden', isEqualTo: false)
        .snapshots()
        .map(_sortedNewestFirst);
  }

  Stream<List<Listing>> watchListingsOf(String uid) {
    return _listings
        .where('ownerId', isEqualTo: uid)
        .snapshots()
        .map(_sortedNewestFirst);
  }

  /// Personel için: gizlenmiş tüm ilanlar (moderatör paneli). isHidden
  /// filtresi rules'taki personel okuma iznine uyar.
  Stream<List<Listing>> watchHiddenListings() {
    return _listings
        .where('isHidden', isEqualTo: true)
        .snapshots()
        .map(_sortedNewestFirst);
  }

  /// Bir kullanıcının herkese görünen açık ilanları (profilde "Aradıkları").
  /// isHidden == false filtresi rules'un okuma koşulunu garanti eder.
  Stream<List<Listing>> watchPublicListingsOf(String uid) {
    return _listings
        .where('ownerId', isEqualTo: uid)
        .where('status', isEqualTo: ListingStatus.open.value)
        .where('isHidden', isEqualTo: false)
        .snapshots()
        .map((snap) => _sortedNewestFirst(snap).where((l) => !l.isPastDeadline).toList());
  }

  /// Belge yoksa null yayar; gizlenmiş ilanda (izin yok) hata verir.
  Stream<Listing?> watchListing(String id) {
    return _listings.doc(id).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : Listing.fromMap(snap.id, data);
    });
  }

  // ---------- Yazma (sahibi) ----------

  Future<String> create({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int maxCredits,
    required DateTime expiresAt,
  }) async {
    try {
      final now = FieldValue.serverTimestamp();
      final ref = await _listings.add({
        'ownerId': ownerId,
        'ownerName': ownerName,
        'title': title.trim(),
        'description': description.trim(),
        'categoryId': categoryId,
        'skillId': skillId,
        'maxCredits': maxCredits,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'status': ListingStatus.open.value,
        'isHidden': false,
        'agreementId': null,
        'createdAt': now,
        'updatedAt': now,
      });
      return ref.id;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> update({
    required String id,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int maxCredits,
    required DateTime expiresAt,
  }) async {
    try {
      await _listings.doc(id).update({
        'ownerName': ownerName,
        'title': title.trim(),
        'description': description.trim(),
        'categoryId': categoryId,
        'skillId': skillId,
        'maxCredits': maxCredits,
        'expiresAt': Timestamp.fromDate(expiresAt),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> _setStatus(String id, ListingStatus status) async {
    try {
      await _listings.doc(id).update({
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> cancel(String id) => _setStatus(id, ListingStatus.cancelled);

  /// Bitişi geçmiş açık ilanı "süresi doldu" yapar (sahibi tetikler).
  Future<void> markExpired(String id) => _setStatus(id, ListingStatus.expired);

  Future<void> delete(String id) async {
    try {
      await _listings.doc(id).delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Moderasyon ----------

  /// Gizle/göster + admin_logs kaydı aynı batch'te.
  Future<void> setHidden({
    required String id,
    required String title,
    required bool hidden,
    required String actorId,
    required String actorRole,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_listings.doc(id), {
        'isHidden': hidden,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(_adminLogs.doc(), {
        'actorId': actorId,
        'actorRole': actorRole,
        'action': hidden ? 'hide_listing' : 'unhide_listing',
        'targetType': 'listing',
        'targetId': id,
        'details': '${hidden ? 'Gizlendi' : 'Gösterildi'}: $title',
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Favoriler ----------

  Stream<List<Favorite>> watchFavorites(String uid) {
    return _favorites.where('uid', isEqualTo: uid).snapshots().map((snap) {
      final list =
          snap.docs.map((d) => Favorite.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Future<void> addFavorite(String uid, Listing listing) async {
    try {
      await _favorites.doc(Favorite.docId(uid, listing.id)).set({
        'uid': uid,
        'listingId': listing.id,
        'listingTitle': listing.title,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> removeFavorite(String uid, String listingId) async {
    try {
      await _favorites.doc(Favorite.docId(uid, listingId)).delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
