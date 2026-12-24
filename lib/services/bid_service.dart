import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/app_exception.dart';
import '../models/bid.dart';
import '../models/listing.dart';
import 'firebase_error_mapper.dart';

/// bids koleksiyonu. Karşı teklif yok (9. tur): ilan sahibi kabul eder ya
/// da reddeder; teklif veren düzenler ya da geri çeker.
/// Kurallar: rule.txt D2 (teklif durum makinesi), 05_teklifler/authorization.txt.
class BidService {
  BidService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _bids =>
      _db.collection(FirestoreCollections.bids);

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

  /// İlan sahibine (öğretene) gelen teklifler: aktifler önce, sonra en
  /// yüksek kredi üstte (müzayede).
  Stream<List<Bid>> watchBidsForListing(String listingId, String ownerId) {
    return _bids
        .where('listingId', isEqualTo: listingId)
        .where('providerId', isEqualTo: ownerId)
        .snapshots()
        .map((snap) {
      final list = _toList(snap);
      list.sort((a, b) {
        if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
        return b.credits.compareTo(a.credits);
      });
      return list;
    });
  }

  /// Benim gönderdiğim teklifler (yeniden eskiye).
  Stream<List<Bid>> watchSentBy(String uid) {
    return _bids.where('createdBy', isEqualTo: uid).snapshots().map(_newestFirst);
  }

  /// Bana gelen: ilanlarıma (verdiğim derslere) gelen teklifler.
  Stream<List<Bid>> watchIncoming(String uid) {
    return _bids
        .where('providerId', isEqualTo: uid)
        .where('type', isEqualTo: BidType.listing.value)
        .snapshots()
        .map(_newestFirst);
  }

  List<Bid> _newestFirst(QuerySnapshot<Map<String, dynamic>> snap) {
    final list = _toList(snap);
    list.sort((a, b) => (b.updatedAt ?? DateTime.now())
        .compareTo(a.updatedAt ?? DateTime.now()));
    return list;
  }

  // ---------- Teklif gönderen (createdBy) ----------

  /// İlana kredi teklif et (teklif veren öğrenir ve öder).
  /// Daha önce geri çektiği teklif varsa onu yeniler.
  Future<void> placeListingBid({
    required Listing listing,
    required String bidderId,
    required String bidderName,
    required int credits,
    required String message,
    // Ekran uyumu için duruyor; karar veritabanındaki teklife göre verilir
    Bid? existing,
  }) async {
    if (listing.ownerId == bidderId) {
      throw const AppException('Kendi ilanına teklif veremezsin.');
    }
    if (credits < listing.minCredits) {
      throw AppException('Teklif en az ${listing.minCredits} kredi olmalı.');
    }
    try {
      final ref = _bids.doc(Bid.listingBidId(listing.id, bidderId));
      final listingRef =
          _db.collection(FirestoreCollections.listings).doc(listing.id);
      // Ekrandaki bilgiye değil veritabanındaki teklife bakılır (13. tur):
      // geri çekilmiş teklif varsa yenilenir, yoksa yeni teklif açılır.
      await _db.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final now = FieldValue.serverTimestamp();
        if (snap.exists) {
          final status = BidStatus.fromValue(snap.data()?['status'] as String?);
          if (status != BidStatus.pending && status != BidStatus.withdrawn) {
            throw const AppException('Bu ilana tekrar teklif veremezsin.');
          }
          tx.update(ref, {..._reofferData(credits, message), 'updatedAt': now});
          return;
        }
        tx.set(ref, {
          ...Bid(
            id: ref.id,
            type: BidType.listing,
            listingId: listing.id,
            title: listing.title,
            // Ödeyen = teklif veren; görüşmeyi yapan = ilan sahibi
            requesterId: bidderId,
            providerId: listing.ownerId,
            requesterName: bidderName,
            providerName: listing.ownerName,
            createdBy: bidderId,
            credits: credits,
            message: message.trim(),
            status: BidStatus.pending,
          ).toMap(),
          'createdAt': now,
          'updatedAt': now,
        });
        // İlk teklif: ilanın teklif sayacı aynı işlemde 1 artar
        tx.update(listingRef, {
          'bidCount': FieldValue.increment(1),
          'updatedAt': now,
        });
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

  // ---------- Teklifi alan (receiver) ----------

  Future<void> reject(String bidId) =>
      _update(bidId, {'status': BidStatus.rejected.value});

  // ---------- Yardımcılar ----------

  Map<String, dynamic> _reofferData(int credits, String message) => {
        'status': BidStatus.pending.value,
        'credits': credits,
        'message': message.trim(),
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
