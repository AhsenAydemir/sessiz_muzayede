import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/bid.dart';
import '../models/listing.dart';
import '../models/service_offer.dart';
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
    required String providerId,
    required String providerName,
    required int credits,
    required String message,
    Bid? existing,
  }) async {
    final ok = await _run(() => _service.placeListingBid(
          listing: listing,
          providerId: providerId,
          providerName: providerName,
          credits: credits,
          message: message,
          existing: existing,
        ));
    if (ok) {
      await _notifications.send(
        toUid: listing.ownerId,
        fromUid: providerId,
        type: NotificationTypes.bidNew,
        title: 'Yeni teklif',
        body: '$providerName "${listing.title}" ilanına $credits kredi teklif verdi.',
        route: '/listings/${listing.id}/bids',
      );
    }
    return ok;
  }

  Future<bool> placeDirectRequest({
    required ServiceOffer service,
    required String requesterId,
    required String requesterName,
    required int credits,
    required String message,
  }) async {
    final ok = await _run(() => _service.placeDirectRequest(
          service: service,
          requesterId: requesterId,
          requesterName: requesterName,
          credits: credits,
          message: message,
        ));
    if (ok) {
      await _notifications.send(
        toUid: service.ownerId,
        fromUid: requesterId,
        type: NotificationTypes.directRequest,
        title: 'Yeni talep',
        body: '$requesterName "${service.title}" hizmetini $credits krediyle talep etti.',
        route: '/bids',
      );
    }
    return ok;
  }

  Future<bool> editBid(Bid bid, int credits, String message) =>
      _run(() => _service.editBid(bid.id, credits, message));

  Future<bool> withdraw(Bid bid) => _run(() => _service.withdraw(bid.id));

  Future<bool> acceptCounter(Bid bid) async {
    final ok = await _run(() => _service.acceptCounter(bid));
    if (ok) {
      await _notifications.send(
        toUid: bid.receiverId,
        fromUid: bid.createdBy,
        type: NotificationTypes.system,
        title: 'Karşı teklif kabul edildi',
        body: '"${bid.title}": teklif ${bid.counterCredits} kredi olarak '
            'güncellendi. Son onay sende.',
        route: _routeFor(bid, toCreator: false),
      );
    }
    return ok;
  }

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

  Future<bool> counter({
    required Bid bid,
    required String fromUid,
    required int credits,
    required String message,
  }) async {
    final ok = await _run(() => _service.counter(
          bid: bid,
          fromUid: fromUid,
          credits: credits,
          message: message,
        ));
    if (ok) {
      await _notifications.send(
        toUid: bid.createdBy,
        fromUid: fromUid,
        type: NotificationTypes.bidCountered,
        title: 'Karşı teklif geldi',
        body: '"${bid.title}" için $credits kredi karşı teklif var.',
        route: _routeFor(bid, toCreator: true),
      );
    }
    return ok;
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
