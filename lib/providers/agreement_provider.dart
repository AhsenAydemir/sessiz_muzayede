import 'package:flutter/foundation.dart';

import '../core/constants/app_enums.dart';
import '../core/utils/app_exception.dart';
import '../models/agreement.dart';
import '../models/bid.dart';
import '../services/agreement_service.dart';

/// Anlaşma işlemleri: kabul, görüşme planı, hazırım, bitir, iptal.
class AgreementProvider extends ChangeNotifier {
  AgreementProvider(this._service);

  final AgreementService _service;

  bool _isBusy = false;
  String? _errorMessage;
  // Aynı görüşmeyi iki kez bitirmeye çalışmamak için
  final Set<String> _ending = {};

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Stream<List<Agreement>> watchMyAgreements(String uid) =>
      _service.watchMyAgreements(uid);
  Stream<Agreement?> watchAgreement(String id) => _service.watchAgreement(id);

  /// Başarılıysa anlaşma id'si.
  Future<String?> accept(Bid bid, String actorId) async {
    String? id;
    final ok = await _run(() async {
      id = await _service.accept(bid: bid, actorId: actorId);
    });
    return ok ? id : null;
  }

  Future<bool> saveMeeting({
    required String id,
    required MeetingType type,
    String? link,
    String? place,
    DateTime? at,
  }) =>
      _run(() => _service.saveMeeting(
          id: id, type: type, link: link, place: place, at: at));

  Future<bool> setReady(String id, String uid, bool ready) =>
      _run(() => _service.setReady(id: id, uid: uid, ready: ready));

  Future<bool> endSession(String id) => _run(() => _service.endSession(id));

  /// Süresi dolan görüşmeyi sessizce bitirir (sayaç sıfırlanınca ya da
  /// liste açılınca). Cloud Functions olmadığı için işi uygulama yapar.
  Future<void> endIfOver(Agreement a) async {
    if (!a.isSessionOver || _ending.contains(a.id)) return;
    _ending.add(a.id);
    try {
      await _service.endSession(a.id);
    } catch (_) {
      // Karşı taraf zaten bitirmiş olabilir
    } finally {
      _ending.remove(a.id);
    }
  }

  Future<bool> cancel(Agreement a, String actorId, String reason) =>
      _run(() => _service.cancel(agreement: a, actorId: actorId, reason: reason));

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
