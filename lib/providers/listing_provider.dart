import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/listing.dart';
import '../services/listing_service.dart';

/// İlan işlemleri: akış, oluştur, düzenle, iptal, sil, gizle.
class ListingProvider extends ChangeNotifier {
  ListingProvider(this._service);

  final ListingService _service;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  // Ekranlar stream'i initState'te bir kez alır
  Stream<List<Listing>> watchOpenListings() => _service.watchOpenListings();
  Stream<List<Listing>> watchListingsOf(String uid) => _service.watchListingsOf(uid);
  Stream<List<Listing>> watchHiddenListings() => _service.watchHiddenListings();
  Stream<List<Listing>> watchPublicListingsOf(String uid) =>
      _service.watchPublicListingsOf(uid);
  Stream<Listing?> watchListing(String id) => _service.watchListing(id);

  /// Başarılıysa yeni ilanın id'si, değilse null.
  Future<String?> create({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int maxCredits,
    required DateTime expiresAt,
  }) async {
    String? id;
    final ok = await _run(() async {
      id = await _service.create(
        ownerId: ownerId,
        ownerName: ownerName,
        title: title,
        description: description,
        categoryId: categoryId,
        skillId: skillId,
        maxCredits: maxCredits,
        expiresAt: expiresAt,
      );
    });
    return ok ? id : null;
  }

  Future<bool> update({
    required String id,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int maxCredits,
    required DateTime expiresAt,
  }) {
    return _run(() => _service.update(
          id: id,
          ownerName: ownerName,
          title: title,
          description: description,
          categoryId: categoryId,
          skillId: skillId,
          maxCredits: maxCredits,
          expiresAt: expiresAt,
        ));
  }

  Future<bool> cancel(String id) => _run(() => _service.cancel(id));

  Future<bool> delete(String id) => _run(() => _service.delete(id));

  /// Bitişi geçmiş açık ilanları sessizce "süresi doldu" yapar.
  Future<void> expireOverdue(List<Listing> mine) async {
    for (final l in mine.where((l) => l.isPastDeadline)) {
      try {
        await _service.markExpired(l.id);
      } on AppException catch (e) {
        debugPrint('Süre güncellenemedi: ${e.message}');
      }
    }
  }

  Future<bool> setHidden({
    required Listing listing,
    required bool hidden,
    required String actorId,
    required String actorRole,
  }) {
    return _run(() => _service.setHidden(
          id: listing.id,
          title: listing.title,
          hidden: hidden,
          actorId: actorId,
          actorRole: actorRole,
        ));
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
