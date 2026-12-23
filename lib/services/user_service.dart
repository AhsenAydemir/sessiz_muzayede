import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../models/app_user.dart';
import 'firebase_error_mapper.dart';

/// users koleksiyonu ve kayıt anındaki profil + cüzdan oluşturma.
class UserService {
  UserService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(FirestoreCollections.users);

  // Belge yoksa null yayar
  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : AppUser.fromMap(snap.id, data);
    });
  }

  /// Kişi araması için tüm kullanıcılar (askıdakiler hariç). Küçük bir
  /// topluluk için istemcide süzülür; büyürse ad önekine göre sorguya
  /// geçilir (README sınırlamalar).
  Stream<List<AppUser>> watchSearchableUsers() {
    return _users.snapshots().map((snap) => snap.docs
        .map((d) => AppUser.fromMap(d.id, d.data()))
        .where((u) => !u.isBanned && u.displayName.isNotEmpty)
        .toList());
  }

  /// Hesap silmeden önce: bloke kredi var mı (süren anlaşma)?
  Future<int> fetchBlockedCredits(String uid) async {
    try {
      final snap = await _db.collection(FirestoreCollections.wallets).doc(uid).get();
      return (snap.data()?['blocked'] as num?)?.toInt() ?? 0;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Hesap silme (KVKK): açık ilanlar iptal, bekleyen teklifler geri çekilir,
  /// favoriler, profil fotoğrafı ve profil belgesi silinir. Cüzdan ve kredi
  /// hareketleri kayıt bütünlüğü için kalır (kişisel veri içermez); geçmiş
  /// anlaşmalardaki ad kopyaları değişmez.
  Future<void> deleteUserData(String uid) async {
    try {
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      final listings = await _db
          .collection(FirestoreCollections.listings)
          .where('ownerId', isEqualTo: uid)
          .where('status', isEqualTo: ListingStatus.open.value)
          .get();
      for (final d in listings.docs) {
        batch.update(d.reference,
            {'status': ListingStatus.cancelled.value, 'updatedAt': now});
      }
      final bids = await _db
          .collection(FirestoreCollections.bids)
          .where('createdBy', isEqualTo: uid)
          .get();
      for (final d in bids.docs) {
        final status = d.data()['status'];
        if (status == BidStatus.pending.value) {
          batch.update(d.reference,
              {'status': BidStatus.withdrawn.value, 'updatedAt': now});
        }
      }
      final favorites = await _db
          .collection(FirestoreCollections.favorites)
          .where('uid', isEqualTo: uid)
          .get();
      for (final d in favorites.docs) {
        batch.delete(d.reference);
      }
      batch.delete(_db.collection(FirestoreCollections.avatars).doc(uid));
      batch.delete(_users.doc(uid));
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<AppUser?> fetchUser(String uid) async {
    try {
      final snap = await _users.doc(uid).get();
      final data = snap.data();
      return data == null ? null : AppUser.fromMap(snap.id, data);
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Profil + cüzdan + hoş geldin kredisi TEK transaction'da.
  /// Profil zaten varsa hiçbir şey yazmaz (iki kez çağrılsa da güvenli).
  Future<void> ensureProfile({
    required String uid,
    required String email,
    required String displayName,
    // Kayıtta "Kullanım koşulları ve KVKK" kutusu işaretlendi mi
    bool termsAccepted = false,
  }) async {
    final userRef = _users.doc(uid);
    final walletRef = _db.collection(FirestoreCollections.wallets).doc(uid);
    final txId = '${uid}_welcome';
    final txRef =
        _db.collection(FirestoreCollections.creditTransactions).doc(txId);

    try {
      await _db.runTransaction((transaction) async {
        // Önce okuma
        final snap = await transaction.get(userRef);
        if (snap.exists) return;

        // Sonra yazmalar
        final now = FieldValue.serverTimestamp();
        transaction.set(userRef, {
          'displayName': displayName.trim(),
          'email': email,
          'bio': '',
          'city': '',
          'role': UserRole.user.value,
          'isBanned': false,
          'termsAcceptedAt': termsAccepted ? now : null,
          'createdAt': now,
          'updatedAt': now,
        });
        transaction.set(walletRef, {
          'balance': AppConstants.welcomeCredits,
          'blocked': 0,
          'lastTxId': txId,
          'updatedAt': now,
        });
        transaction.set(txRef, {
          'type': TxType.welcome.value,
          'amount': AppConstants.welcomeCredits,
          'fromUid': null,
          'toUid': uid,
          'agreementId': null,
          'participants': [uid],
          'description': 'Hoş geldin kredisi',
          'createdBy': uid,
          'createdAt': now,
        });
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    required String city,
    required String bio,
  }) async {
    try {
      await _users.doc(uid).update({
        'displayName': displayName.trim(),
        'city': city.trim(),
        'bio': bio.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
