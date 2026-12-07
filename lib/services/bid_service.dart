import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/app_exception.dart';
import '../models/bid.dart';
import '../models/listing.dart';
import '../models/service_offer.dart';
import 'firebase_error_mapper.dart';

/// bids ve counter_offers koleksiyonları.
/// Kurallar: rule.txt D2 (teklif durum makinesi), 05_teklifler/authorization.txt.
class BidService {
  BidService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _bids =>
      _db.collection(FirestoreCollections.bids);
  CollectionReference<Map<String, dynamic>> get _counters =>
      _db.collection(FirestoreCollections.counterOffers);

  List<Bid> _toList(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => Bid.fromMap(d.id, d.data())).toList();

  // ---------- Okuma ----------
  // Her sorgu requesterId / providerId / createdBy == uid filtresi içerir;
  // rules sorguyu ancak böyle onaylar (başkasının teklifi okunamaz).

  /// Benim bu ilana verdiğim teklif (yoksa null).
  Stream<Bid?> watchMyListingBid(String listingId, String uid) {
    return _bids.doc(Bid.listingBidId(listingId, uid)).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : Bid.fromMap(snap.id, data);
    });
  }

  /// İlan sahibine gelen teklifler: aktifler önce, sonra ucuzdan pahalıya.
  Stream<List<Bid>> watchBidsForListing(String listingId, String ownerId) {
    return _bids
        .where('listingId', isEqualTo: listingId)
        .where('requesterId', isEqualTo: ownerId)
        .snapshots()
        .map((snap) {
      final list = _toList(snap);
      list.sort((a, b) {
        if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
        return a.credits.compareTo(b.credits);
      });
      return list;
    });
  }

  /// Benim gönderdiğim teklif ve talepler (yeniden eskiye).
  Stream<List<Bid>> watchSentBy(String uid) {
    return _bids.where('createdBy', isEqualTo: uid).snapshots().map(_newestFirst);
  }

  /// Bana gelen her şey: ilanlarıma gelen teklifler + hizmetlerime gelen
  /// doğrudan talepler. İki eşitlik sorgusu birleştirilir (paket gerekmez).
  Stream<List<Bid>> watchIncoming(String uid) {
    final onMyListings = _bids
        .where('requesterId', isEqualTo: uid)
        .where('type', isEqualTo: BidType.listing.value)
        .snapshots()
        .map(_toList);
    final onMyServices = _bids
        .where('providerId', isEqualTo: uid)
        .where('type', isEqualTo: BidType.direct.value)
        .snapshots()
        .map(_toList);
    return _combine(onMyListings, onMyServices);
  }

  /// İki liste akışını tek akışta birleştirir; ikisi de en az bir kez
  /// gelince yayın başlar, sonra her değişiklikte güncellenir.
  Stream<List<Bid>> _combine(Stream<List<Bid>> a, Stream<List<Bid>> b) {
    late StreamController<List<Bid>> controller;
    StreamSubscription<List<Bid>>? subA;
    StreamSubscription<List<Bid>>? subB;
    List<Bid>? lastA;
    List<Bid>? lastB;

    void emit() {
      if (lastA == null || lastB == null) return;
      final all = [...lastA!, ...lastB!];
      all.sort((x, y) => (y.updatedAt ?? DateTime.now())
          .compareTo(x.updatedAt ?? DateTime.now()));
      controller.add(all);
    }

    controller = StreamController<List<Bid>>(
      onListen: () {
        subA = a.listen((v) {
          lastA = v;
          emit();
        }, onError: controller.addError);
        subB = b.listen((v) {
          lastB = v;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () async {
        await subA?.cancel();
        await subB?.cancel();
      },
    );
    return controller.stream;
  }

  List<Bid> _newestFirst(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = _toList(snap);
    list.sort((a, b) => (b.updatedAt ?? DateTime.now())
        .compareTo(a.updatedAt ?? DateTime.now()));
    return list;
  }

  // ---------- Teklif gönderen (createdBy) ----------

  /// İlana teklif ver. Daha önce geri çektiği teklif varsa onu yeniler.
  Future<void> placeListingBid({
    required Listing listing,
    required String providerId,
    required String providerName,
    required int credits,
    required String message,
    Bid? existing,
  }) async {
    if (listing.ownerId == providerId) {
      throw const AppException('Kendi ilanına teklif veremezsin.');
    }
    if (credits > listing.maxCredits) {
      throw AppException('Teklif en fazla ${listing.maxCredits} kredi olabilir.');
    }
    try {
      final ref = _bids.doc(Bid.listingBidId(listing.id, providerId));
      if (existing != null) {
        await ref.update(_reofferData(credits, message));
        return;
      }
      final now = FieldValue.serverTimestamp();
      await ref.set({
        ...Bid(
          id: ref.id,
          type: BidType.listing,
          listingId: listing.id,
          title: listing.title,
          requesterId: listing.ownerId,
          providerId: providerId,
          requesterName: listing.ownerName,
          providerName: providerName,
          createdBy: providerId,
          credits: credits,
          message: message.trim(),
          status: BidStatus.pending,
        ).toMap(),
        'createdAt': now,
        'updatedAt': now,
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Profildeki bir hizmeti krediyle talep et (doğrudan teklif).
  Future<void> placeDirectRequest({
    required ServiceOffer service,
    required String requesterId,
    required String requesterName,
    required int credits,
    required String message,
  }) async {
    if (service.ownerId == requesterId) {
      throw const AppException('Kendi hizmetini talep edemezsin.');
    }
    try {
      final ref = _bids.doc();
      final now = FieldValue.serverTimestamp();
      await ref.set({
        ...Bid(
          id: ref.id,
          type: BidType.direct,
          serviceId: service.id,
          title: service.title,
          requesterId: requesterId,
          providerId: service.ownerId,
          requesterName: requesterName,
          providerName: service.ownerName,
          createdBy: requesterId,
          credits: credits,
          message: message.trim(),
          status: BidStatus.pending,
        ).toMap(),
        'createdAt': now,
        'updatedAt': now,
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Bekleyen teklifin tutarını/mesajını değiştir.
  Future<void> editBid(String bidId, int credits, String message) =>
      _update(bidId, _reofferData(credits, message));

  Future<void> withdraw(String bidId) =>
      _update(bidId, {'status': BidStatus.withdrawn.value});

  /// Karşı teklifi kabul et: tutar karşı teklif olur, teklif tekrar
  /// "bekliyor"a döner; son onay (anlaşma) karşı tarafta (Aşama 6).
  Future<void> acceptCounter(Bid bid) => _update(bid.id, {
        'status': BidStatus.pending.value,
        'credits': bid.counterCredits,
        'counterCredits': null,
        'counterMessage': null,
      });

  // ---------- Teklifi alan (receiver) ----------

  Future<void> reject(String bidId) =>
      _update(bidId, {'status': BidStatus.rejected.value});

  /// Karşı teklif: teklif güncellenir + geçmişe kayıt, tek batch.
  Future<void> counter({
    required Bid bid,
    required String fromUid,
    required int credits,
    required String message,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_bids.doc(bid.id), {
        'status': BidStatus.countered.value,
        'counterCredits': credits,
        'counterMessage': message.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(_counters.doc(), {
        'bidId': bid.id,
        'listingId': bid.listingId,
        'fromUid': fromUid,
        'toUid': bid.createdBy,
        'credits': credits,
        'message': message.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Yardımcılar ----------

  Map<String, dynamic> _reofferData(int credits, String message) => {
        'status': BidStatus.pending.value,
        'credits': credits,
        'message': message.trim(),
        'counterCredits': null,
        'counterMessage': null,
      };

  Future<void> _update(String bidId, Map<String, dynamic> data) async {
    try {
      await _bids.doc(bidId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
