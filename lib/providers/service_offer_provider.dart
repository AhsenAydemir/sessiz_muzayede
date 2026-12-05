import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/service_offer.dart';
import '../services/service_offer_service.dart';

/// Sunulan hizmetler: listele, oluştur, düzenle, aktif/pasif, sil.
class ServiceOfferProvider extends ChangeNotifier {
  ServiceOfferProvider(this._service);

  final ServiceOfferService _service;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Stream<List<ServiceOffer>> watchServicesOf(String uid) =>
      _service.watchServicesOf(uid);

  Future<ServiceOffer?> fetch(String id) => _service.fetchService(id);

  Future<bool> create({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int credits,
  }) {
    return _run(() => _service.createService(
          ownerId: ownerId,
          ownerName: ownerName,
          title: title,
          description: description,
          categoryId: categoryId,
          skillId: skillId,
          credits: credits,
        ));
  }

  Future<bool> update({
    required String id,
    required String ownerName,
    required String title,
    required String description,
    required String categoryId,
    required String skillId,
    required int credits,
    required bool isActive,
  }) {
    return _run(() => _service.updateService(
          id: id,
          ownerName: ownerName,
          title: title,
          description: description,
          categoryId: categoryId,
          skillId: skillId,
          credits: credits,
          isActive: isActive,
        ));
  }

  Future<bool> setActive(String id, bool isActive) =>
      _run(() => _service.setActive(id, isActive));

  Future<bool> delete(String id) => _run(() => _service.deleteService(id));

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
