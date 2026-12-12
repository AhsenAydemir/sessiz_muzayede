import 'package:flutter/foundation.dart';

import '../core/constants/app_enums.dart';
import '../core/utils/app_exception.dart';
import '../models/agreement.dart';
import '../models/app_notification.dart';
import '../models/dispute.dart';
import '../models/report.dart';
import '../services/moderation_service.dart';
import '../services/notification_service.dart';

/// Uyuşmazlık ve şikâyet işlemleri (taraflar + personel).
class ModerationProvider extends ChangeNotifier {
  ModerationProvider(this._service, this._notifications);

  final ModerationService _service;
  final NotificationService _notifications;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Stream<List<Dispute>> watchActiveDisputes() => _service.watchActiveDisputes();
  Stream<Dispute?> watchDispute(String id) => _service.watchDispute(id);
  Stream<List<Report>> watchOpenReports() => _service.watchOpenReports();

  Future<bool> openDispute({
    required Agreement agreement,
    required String uid,
    required DisputeReason reason,
    required String details,
  }) async {
    final ok = await _run(() => _service.openDispute(
        agreement: agreement, uid: uid, reason: reason, details: details));
    if (ok) {
      await _notifications.send(
        toUid: agreement.otherId(uid),
        fromUid: uid,
        type: NotificationTypes.disputeOpened,
        title: 'Uyuşmazlık açıldı',
        body: '${agreement.nameOf(uid)} "${agreement.title}" için sorun bildirdi. '
            'Kredi karar verilene kadar bloke kalır.',
        route: '/disputes/${agreement.id}',
      );
    }
    return ok;
  }

  Future<bool> reviewDispute(Dispute d, String staffId, String staffRole, String note) =>
      _run(() => _service.reviewDispute(
          dispute: d, staffId: staffId, staffRole: staffRole, note: note));

  Future<bool> resolveDispute(Dispute d, String adminId, bool refund, String note) async {
    final ok = await _run(() => _service.resolveDispute(
        dispute: d, adminId: adminId, refund: refund, note: note));
    if (ok) {
      for (final uid in d.participants) {
        await _notifications.send(
          toUid: uid,
          fromUid: adminId,
          type: NotificationTypes.disputeResolved,
          title: 'Uyuşmazlık sonuçlandı',
          body: '"${d.title}": ${refund ? 'kredi iade edildi' : 'kredi aktarıldı'}. '
              '${note.trim()}',
          route: '/disputes/${d.id}',
        );
      }
    }
    return ok;
  }

  Future<bool> createReport({
    required String reporterId,
    required ReportTarget targetType,
    required String targetId,
    required String targetTitle,
    required ReportReason reason,
    required String details,
  }) =>
      _run(() => _service.createReport(
            reporterId: reporterId,
            targetType: targetType,
            targetId: targetId,
            targetTitle: targetTitle,
            reason: reason,
            details: details,
          ));

  Future<bool> handleReport(Report r, String staffId, String staffRole, bool resolved) =>
      _run(() => _service.handleReport(
          report: r, staffId: staffId, staffRole: staffRole, resolved: resolved));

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
