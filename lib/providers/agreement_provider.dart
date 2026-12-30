import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import 'package:flutter/foundation.dart';

import '../core/constants/app_enums.dart';
import '../core/utils/app_exception.dart';
import '../models/agreement.dart';
import '../models/bid.dart';
import '../models/app_notification.dart';
import '../services/agreement_service.dart';
import '../services/notification_service.dart';

/// Anlaşma işlemleri: kabul, görüşme planı, hazırım, bitir, iptal.
class AgreementProvider extends ChangeNotifier {
  AgreementProvider(this._service, this._notifications);

  final AgreementService _service;
  final NotificationService _notifications;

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
    if (ok) {
      await _notifications.send(
        toUid: bid.createdBy,
        fromUid: actorId,
        type: NotificationTypes.bidAccepted,
        title: 'Teklif kabul edildi',
        body: '"${bid.title}" için anlaşma başladı. Görüşmeyi planlayın.',
        route: '/agreement/${bid.id}',
      );
    }
    return ok ? id : null;
  }

  Future<bool> saveMeeting({
    required Agreement agreement,
    required String actorId,
    required MeetingType type,
    String? link,
    String? place,
    GeoPoint? geo,
    DateTime? at,
  }) async {
    final ok = await _run(() => _service.saveMeeting(
        id: agreement.id, type: type, link: link, place: place, geo: geo, at: at));
    if (ok) {
      await _notifications.send(
        toUid: agreement.otherId(actorId),
        fromUid: actorId,
        type: NotificationTypes.meetingPlanned,
        title: 'Görüşme planlandı',
        body: '${agreement.nameOf(actorId)} "${agreement.title}" görüşmesinin '
            '${type.label.toLowerCase()} bilgisini ve zamanını ekledi.',
        route: '/agreement/${agreement.id}',
      );
    }
    return ok;
  }

  Future<bool> setReady(Agreement agreement, String uid, bool ready) async {
    final ok = await _run(
        () => _service.setReady(id: agreement.id, uid: uid, ready: ready));
    if (ok && ready) {
      final otherReady =
          agreement.isRequester(uid) ? agreement.providerReady : agreement.requesterReady;
      await _notifications.send(
        toUid: agreement.otherId(uid),
        fromUid: uid,
        type: NotificationTypes.system,
        title: otherReady ? 'Görüşme başladı' : 'Karşı taraf hazır',
        body: otherReady
            ? '"${agreement.title}" görüşmesi başladı, sayaç çalışıyor.'
            : '${agreement.nameOf(uid)} "${agreement.title}" görüşmesine hazır. '
                'Sen de "Hazırım" de.',
        route: '/agreement/${agreement.id}',
      );
    }
    return ok;
  }

  Future<bool> endSession(String id) => _run(() => _service.endSession(id));

  /// Görüşme sonrası onay. İkinci onayda kredi aktarılır.
  Future<bool> approve(Agreement a, String uid) async {
    var completed = false;
    final ok = await _run(() async {
      completed = await _service.approve(id: a.id, uid: uid);
    });
    if (ok) {
      await _notifications.send(
        toUid: a.otherId(uid),
        fromUid: uid,
        type: completed ? NotificationTypes.agreementCompleted : NotificationTypes.system,
        title: completed ? 'Anlaşma tamamlandı' : 'Görüşme onaylandı',
        body: completed
            ? '"${a.title}": ${a.credits} kredi ${a.providerName} adlı kişiye '
                'aktarıldı. Değerlendirme yazabilirsin.'
            : '${a.nameOf(uid)} "${a.title}" görüşmesini onayladı. Sıra sende.',
        route: '/agreement/${a.id}',
      );
    }
    return ok;
  }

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

  Future<bool> cancel(Agreement a, String actorId, String reason) async {
    final ok = await _run(
        () => _service.cancel(agreement: a, actorId: actorId, reason: reason));
    if (ok) {
      await _notifications.send(
        toUid: a.otherId(actorId),
        fromUid: actorId,
        type: NotificationTypes.agreementCancelled,
        title: 'Anlaşma iptal edildi',
        body: '"${a.title}": ${reason.trim()}',
        route: '/agreement/${a.id}',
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
