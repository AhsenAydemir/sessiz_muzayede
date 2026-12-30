import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/app_exception.dart';
import '../models/agreement.dart';
import '../models/bid.dart';
import 'firebase_error_mapper.dart';

/// agreements + kredi blokesi / iadesi.
/// Kredi değiştiren her işlem tek transaction (database.txt T2, T3).
class AgreementService {
  AgreementService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _agreements =>
      _db.collection(FirestoreCollections.agreements);
  CollectionReference<Map<String, dynamic>> get _bids =>
      _db.collection(FirestoreCollections.bids);
  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection(FirestoreCollections.listings);
  CollectionReference<Map<String, dynamic>> get _txs =>
      _db.collection(FirestoreCollections.creditTransactions);
  CollectionReference<Map<String, dynamic>> get _wallets =>
      _db.collection(FirestoreCollections.wallets);

  // ---------- Okuma ----------

  /// Benim taraf olduğum anlaşmalar (array-contains, indeks gerekmez).
  Stream<List<Agreement>> watchMyAgreements(String uid) {
    return _agreements.where('participants', arrayContains: uid).snapshots().map(
      (snap) {
        final list =
            snap.docs.map((d) => Agreement.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => (b.updatedAt ?? DateTime.now())
            .compareTo(a.updatedAt ?? DateTime.now()));
        return list;
      },
    );
  }

  Stream<Agreement?> watchAgreement(String id) {
    return _agreements.doc(id).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : Agreement.fromMap(snap.id, data);
    });
  }

  // ---------- T2: Kabul + bloke ----------

  /// Teklifi alan taraf kabul eder. Tek transaction'da:
  /// teklif accepted, anlaşma oluşur, ilan "anlaşmada" olur, bloke hareketi
  /// yazılır, ödeyenin cüzdanında balance -X / blocked +X.
  /// Dönen değer: anlaşma id'si (= teklif id'si).
  Future<String> accept({required Bid bid, required String actorId}) async {
    try {
      await _db.runTransaction((tx) async {
        final bidSnap = await tx.get(_bids.doc(bid.id));
        final fresh = bidSnap.data() == null
            ? null
            : Bid.fromMap(bidSnap.id, bidSnap.data()!);
        if (fresh == null || fresh.status != BidStatus.pending) {
          throw const AppException('Bu teklif artık kabul edilemez.');
        }
        if (fresh.receiverId != actorId) {
          throw const AppException('Bu teklifi sadece karşı taraf kabul edebilir.');
        }
        if (fresh.type == BidType.listing) {
          final listingSnap = await tx.get(_listings.doc(fresh.listingId));
          final status = listingSnap.data()?['status'];
          if (status != ListingStatus.open.value) {
            throw const AppException('İlan artık açık değil.');
          }
        }

        final now = FieldValue.serverTimestamp();
        final blockId = '${fresh.id}_block';
        tx.set(_agreements.doc(fresh.id), {
          'type': fresh.type.value,
          'bidId': fresh.id,
          'listingId': fresh.listingId,
          'serviceId': fresh.serviceId,
          'title': fresh.title,
          'requesterId': fresh.requesterId,
          'providerId': fresh.providerId,
          'requesterName': fresh.requesterName,
          'providerName': fresh.providerName,
          'participants': [fresh.requesterId, fresh.providerId],
          'credits': fresh.credits,
          'status': AgreementStatus.active.value,
          'requesterApproved': false,
          'providerApproved': false,
          'cancelledBy': null,
          'cancelReason': null,
          'meetingType': null,
          'meetingLink': null,
          'meetingPlace': null,
          'meetingAt': null,
          'requesterReady': false,
          'providerReady': false,
          'sessionStartedAt': null,
          'deliveredAt': null,
          'completedAt': null,
          'createdAt': now,
          'updatedAt': now,
        });
        tx.update(_bids.doc(fresh.id), {
          'status': BidStatus.accepted.value,
          'updatedAt': now,
        });
        if (fresh.type == BidType.listing) {
          tx.update(_listings.doc(fresh.listingId), {
            'status': ListingStatus.inAgreement.value,
            'agreementId': fresh.id,
            'updatedAt': now,
          });
        }
        tx.set(_txs.doc(blockId), {
          'type': TxType.block.value,
          'amount': fresh.credits,
          'fromUid': fresh.requesterId,
          'toUid': null,
          'agreementId': fresh.id,
          'participants': [fresh.requesterId, fresh.providerId],
          'description': 'Bloke: ${fresh.title}',
          'createdBy': actorId,
          'createdAt': now,
        });
        // increment: cüzdanı okumadan güncelle (karşı tarafın cüzdanı
        // okunamaz); bakiye eksiye düşerse rules reddeder
        tx.update(_wallets.doc(fresh.requesterId), {
          'balance': FieldValue.increment(-fresh.credits),
          'blocked': FieldValue.increment(fresh.credits),
          'lastTxId': blockId,
          'updatedAt': now,
        });
      });
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AppException(
            'Kabul edilemedi. Ödeyecek kişinin kredisi yetmiyor olabilir.');
      }
      throw mapFirebaseError(e);
    } catch (e) {
      throw mapFirebaseError(e);
    }

    // İlanın diğer açık teklifleri reddedilir (transaction dışı, batch)
    if (bid.type == BidType.listing && bid.listingId != null) {
      await _rejectOtherBids(bid.listingId!, bid.providerId, bid.id);
    }
    return bid.id;
  }

  Future<void> _rejectOtherBids(String listingId, String ownerId, String keepId) async {
    try {
      final snap = await _bids
          .where('listingId', isEqualTo: listingId)
          .where('providerId', isEqualTo: ownerId)
          .get();
      final batch = _db.batch();
      var count = 0;
      for (final d in snap.docs) {
        final status = d.data()['status'];
        if (d.id == keepId) continue;
        if (status == BidStatus.pending.value) {
          batch.update(d.reference, {
            'status': BidStatus.rejected.value,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          count++;
        }
      }
      if (count > 0) await batch.commit();
    } catch (_) {
      // Anlaşma oluştu; diğer teklifler zaten kabul edilemez (ilan açık değil)
    }
  }

  // ---------- Görüşme ----------

  /// Görüşme bilgisini kaydet. Bilgi değişince iki tarafın "hazır" durumu
  /// sıfırlanır (yeni bilgiyi ikisi de görsün).
  Future<void> saveMeeting({
    required String id,
    required MeetingType type,
    String? link,
    String? place,
    GeoPoint? geo,
    DateTime? at,
  }) async {
    final online = type == MeetingType.online;
    try {
      await _agreements.doc(id).update({
        'meetingType': type.value,
        // Online: Meet bağlantısı. Yüz yüze: haritada seçilen nokta (14. tur).
        'meetingLink': online ? link?.trim() : null,
        'meetingGeo': online ? null : geo,
        // Yüz yüze için isteğe bağlı kısa not (ör. "Giriş katı")
        'meetingPlace': type == MeetingType.inPerson &&
                (place?.trim().isNotEmpty ?? false)
            ? place!.trim()
            : null,
        'meetingAt': at == null ? null : Timestamp.fromDate(at),
        'requesterReady': false,
        'providerReady': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// "Hazırım" / "Hazır değilim". Karşı taraf da hazırsa görüşme başlar:
  /// status in_session, sessionStartedAt = sunucu saati.
  Future<void> setReady({
    required String id,
    required String uid,
    required bool ready,
  }) async {
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(_agreements.doc(id));
        final data = snap.data();
        if (data == null) throw const AppException('Anlaşma bulunamadı.');
        final a = Agreement.fromMap(snap.id, data);
        if (a.status != AgreementStatus.active) {
          throw const AppException('Görüşme zaten başladı ya da anlaşma kapandı.');
        }
        if (a.meetingType == null) {
          throw const AppException('Önce görüşmeyi planlayın.');
        }
        final mine = Agreement.readyField(a.isRequester(uid));
        final otherReady =
            a.isRequester(uid) ? a.providerReady : a.requesterReady;
        final now = FieldValue.serverTimestamp();
        if (ready && otherReady) {
          tx.update(snap.reference, {
            mine: true,
            'status': AgreementStatus.inSession.value,
            'sessionStartedAt': now,
            'updatedAt': now,
          });
        } else {
          tx.update(snap.reference, {mine: ready, 'updatedAt': now});
        }
      });
    } on AppException {
      rethrow;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Görüşmeyi bitir (süre dolunca otomatik ya da "Erken bitir").
  Future<void> endSession(String id) async {
    try {
      await _agreements.doc(id).update({
        'status': AgreementStatus.delivered.value,
        'deliveredAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- T4: Çift onay + aktarım ----------

  /// "Görüşme gerçekleşti, onaylıyorum". Karşı taraf daha önce onayladıysa
  /// tek transaction'da: anlaşma completed, aktarım hareketi, ödeyenin
  /// blokesi -X, hizmet verenin bakiyesi +X, ilan tamamlandı.
  /// Dönen değer: anlaşma tamamlandıysa true.
  Future<bool> approve({required String id, required String uid}) async {
    var completed = false;
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(_agreements.doc(id));
        final data = snap.data();
        if (data == null) throw const AppException('Anlaşma bulunamadı.');
        final a = Agreement.fromMap(snap.id, data);
        if (a.status != AgreementStatus.delivered) {
          throw const AppException('Onay sadece görüşme bittikten sonra verilir.');
        }
        final isRequester = a.isRequester(uid);
        final mine = isRequester ? 'requesterApproved' : 'providerApproved';
        final otherApproved = isRequester ? a.providerApproved : a.requesterApproved;
        final now = FieldValue.serverTimestamp();
        if (!otherApproved) {
          tx.update(snap.reference, {mine: true, 'updatedAt': now});
          completed = false;
          return;
        }
        final transferId = '${a.id}_transfer';
        tx.update(snap.reference, {
          mine: true,
          'status': AgreementStatus.completed.value,
          'completedAt': now,
          'updatedAt': now,
        });
        tx.set(_txs.doc(transferId), {
          'type': TxType.transfer.value,
          'amount': a.credits,
          'fromUid': a.requesterId,
          'toUid': a.providerId,
          'agreementId': a.id,
          'participants': a.participants,
          'description': 'Aktarım: ${a.title}',
          'createdBy': uid,
          'createdAt': now,
        });
        // Ödeyenin blokesi düşer (bakiye zaten kabulde düşmüştü)
        tx.update(_wallets.doc(a.requesterId), {
          'blocked': FieldValue.increment(-a.credits),
          'lastTxId': transferId,
          'updatedAt': now,
        });
        // Hizmet verenin harcanabilir kredisi artar
        tx.update(_wallets.doc(a.providerId), {
          'balance': FieldValue.increment(a.credits),
          'lastTxId': transferId,
          'updatedAt': now,
        });
        if (a.type == BidType.listing && a.listingId != null) {
          tx.update(_listings.doc(a.listingId), {
            'status': ListingStatus.completed.value,
            'updatedAt': now,
          });
        }
        completed = true;
      });
      return completed;
    } on AppException {
      rethrow;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- T3: İptal + iade ----------

  /// Görüşme başlamadan iptal. Tek transaction'da: anlaşma cancelled,
  /// iade hareketi, ödeyenin cüzdanında blocked -X / balance +X,
  /// ilan tekrar açık (ilan tipinde).
  Future<void> cancel({
    required Agreement agreement,
    required String actorId,
    required String reason,
  }) async {
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(_agreements.doc(agreement.id));
        final data = snap.data();
        if (data == null) throw const AppException('Anlaşma bulunamadı.');
        final a = Agreement.fromMap(snap.id, data);
        if (a.status != AgreementStatus.active) {
          throw const AppException('Görüşme başladıktan sonra iptal edilemez.');
        }
        final now = FieldValue.serverTimestamp();
        final refundId = '${a.id}_refund';
        tx.update(snap.reference, {
          'status': AgreementStatus.cancelled.value,
          'cancelledBy': actorId,
          'cancelReason': reason.trim(),
          'updatedAt': now,
        });
        tx.set(_txs.doc(refundId), {
          'type': TxType.refund.value,
          'amount': a.credits,
          'fromUid': null,
          'toUid': a.requesterId,
          'agreementId': a.id,
          'participants': a.participants,
          'description': 'İade: ${a.title}',
          'createdBy': actorId,
          'createdAt': now,
        });
        tx.update(_wallets.doc(a.requesterId), {
          'balance': FieldValue.increment(a.credits),
          'blocked': FieldValue.increment(-a.credits),
          'lastTxId': refundId,
          'updatedAt': now,
        });
        if (a.type == BidType.listing && a.listingId != null) {
          tx.update(_listings.doc(a.listingId), {
            'status': ListingStatus.open.value,
            'agreementId': null,
            'updatedAt': now,
          });
        }
      });
    } on AppException {
      rethrow;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
