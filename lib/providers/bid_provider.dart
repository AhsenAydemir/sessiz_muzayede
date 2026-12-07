import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/bid.dart';
import '../models/listing.dart';
import '../models/service_offer.dart';
import '../services/bid_service.dart';

/// Teklif işlemleri. Ekranlar akışları buradan alır, yazma işlemleri
/// isBusy / errorMessage ile yönetilir.
class BidProvider extends ChangeNotifier {
  BidProvider(this._service);

  final BidService _service;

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
  }) =>
      _run(() => _service.placeListingBid(
            listing: listing,
            providerId: providerId,
            providerName: providerName,
            credits: credits,
            message: message,
            existing: existing,
          ));

  Future<bool> placeDirectRequest({
    required ServiceOffer service,
    required String requesterId,
    required String requesterName,
    required int credits,
    required String message,
  }) =>
      _run(() => _service.placeDirectRequest(
            service: service,
            requesterId: requesterId,
            requesterName: requesterName,
            credits: credits,
            message: message,
          ));

  Future<bool> editBid(Bid bid, int credits, String message) =>
      _run(() => _service.editBid(bid.id, credits, message));

  Future<bool> withdraw(Bid bid) => _run(() => _service.withdraw(bid.id));

  Future<bool> acceptCounter(Bid bid) => _run(() => _service.acceptCounter(bid));

  Future<bool> reject(Bid bid) => _run(() => _service.reject(bid.id));

  Future<bool> counter({
    required Bid bid,
    required String fromUid,
    required int credits,
    required String message,
  }) =>
      _run(() => _service.counter(
            bid: bid,
            fromUid: fromUid,
            credits: credits,
            message: message,
          ));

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
