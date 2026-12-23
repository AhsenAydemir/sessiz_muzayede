import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/bid.dart';
import '../models/listing.dart';
import '../models/app_notification.dart';
import '../services/bid_service.dart';
import '../services/notification_service.dart';

/// Teklif işlemleri. Ekranlar akışları buradan alır, yazma işlemleri
/// isBusy / errorMessage ile yönetilir.
class BidProvider extends ChangeNotifier {
  BidProvider(this._service, this._notifications);

  final BidService _service;
  // Her başarılı işlemden sonra karşı tarafa uygulama içi bildirim
  final NotificationService _notifications;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Stream<Bid?> watchMyListingBid(String listingId, String uid) =>
      _service.watchMyListingBid(listingId, uid);
  Stream<List<Bid>> watchBidsForListing(String listingId, String ownerId) =>
      _service.watchBidsForListing(listingId, ownerId);
  Stream<List<Bid>> watchSentBy(String uid) => _service.watchSentBy(uid);
  Stream<List<Bid>> watchIncoming(String uid) => _service.watchIncoming(uid);

  Future<bool> placeListingBid({
    required Listing listing,
    required String bidderId,
    required String bidderName,
    required int credits,
    required String message,
    Bid? existing,
  }) async {
    final ok = await _run(() => _service.placeListingBid(
          listing: listing,
          bidderId: bidderId,
          bidderName: bidderName,
          credits: credits,
          message: message,
          existing: existing,
        ));
    if (ok) {
      await _notifications.send(
        toUid: listing.ownerId,
        fromUid: bidderId,
        type: NotificationTypes.bidNew,
        title: 'Yeni teklif',
        body: '$bidderName "${listing.title}" ilanına $credits kredi teklif etti.',
        route: '/listings/${listing.id}/bids',
      );
    }
    return ok;
  }

  Future<bool> editBid(Bid bid, int credits, String message) =>
      _run(() => _service.editBid(bid.id, credits, message));

  Future<bool> withdraw(Bid bid) => _run(() => _service.withdraw(bid.id));

  Future<bool> reject(Bid bid) async {
    final ok = await _run(() => _service.reject(bid.id));
    if (ok) {
      await _notifications.send(
        toUid: bid.createdBy,
        fromUid: bid.receiverId,
        type: NotificationTypes.bidRejected,
        title: 'Teklif reddedildi',
        body: '"${bid.title}" için gönderdiğin teklif reddedildi.',
        route: _routeFor(bid, toCreator: true),
      );
    }
    return ok;
  }

  /// Bildirime dokununca açılacak ekran.
  String _routeFor(Bid bid, {required bool toCreator}) {
    if (bid.listingId == null) return '/bids';
    return toCreator ? '/listings/${bid.listingId}' : '/listings/${bid.listingId}/bids';
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
