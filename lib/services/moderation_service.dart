import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_enums.dart';
import '../core/constants/firestore_collections.dart';
import '../core/utils/app_exception.dart';
import '../models/agreement.dart';
import '../models/dispute.dart';
import '../models/report.dart';
import 'firebase_error_mapper.dart';

/// Uyuşmazlıklar (disputes) ve şikâyetler (reports).
/// Personel işlemleri aynı batch/transaction'da admin_logs'a yazılır.
class ModerationService {
  ModerationService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _disputes =>
      _db.collection(FirestoreCollections.disputes);
  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection(FirestoreCollections.reports);
  CollectionReference<Map<String, dynamic>> get _agreements =>
      _db.collection(FirestoreCollections.agreements);
  CollectionReference<Map<String, dynamic>> get _listings =>
      _db.collection(FirestoreCollections.listings);
  CollectionReference<Map<String, dynamic>> get _txs =>
      _db.collection(FirestoreCollections.creditTransactions);
  CollectionReference<Map<String, dynamic>> get _wallets =>
      _db.collection(FirestoreCollections.wallets);
  CollectionReference<Map<String, dynamic>> get _logs =>
      _db.collection(FirestoreCollections.adminLogs);

  Map<String, dynamic> _log({
    required String actorId,
    required String actorRole,
    required String action,
    required String targetType,
    required String targetId,
    required String details,
  }) =>
      {
        'actorId': actorId,
        'actorRole': actorRole,
        'action': action,
        'targetType': targetType,
        'targetId': targetId,
        'details': details,
        'createdAt': FieldValue.serverTimestamp(),
      };

  // ---------- Uyuşmazlık okuma ----------

  /// Personel için: açık ve incelemedeki uyuşmazlıklar (eskiden yeniye).
  Stream<List<Dispute>> watchActiveDisputes() {
    return _disputes
        .where('status', whereIn: [DisputeStatus.open.value, DisputeStatus.inReview.value])
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Dispute.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (a.createdAt ?? DateTime.now())
          .compareTo(b.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Stream<Dispute?> watchDispute(String id) {
    return _disputes.doc(id).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : Dispute.fromMap(snap.id, data);
    });
  }

  // ---------- Uyuşmazlık açma (taraf) ----------

  /// "Sorun var": anlaşma disputed + uyuşmazlık kaydı, tek transaction.
  /// Kredi bloke kalır.
  Future<void> openDispute({
    required Agreement agreement,
    required String uid,
    required DisputeReason reason,
    required String details,
  }) async {
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(_agreements.doc(agreement.id));
        final status = snap.data()?['status'];
        if (status != AgreementStatus.inSession.value &&
            status != AgreementStatus.delivered.value) {
          throw const AppException(
              'Sorun sadece görüşme sırasında ya da bittikten sonra bildirilebilir.');
        }
        final now = FieldValue.serverTimestamp();
        tx.update(snap.reference, {
          'status': AgreementStatus.disputed.value,
          'updatedAt': now,
        });
        tx.set(_disputes.doc(agreement.id), {
          'agreementId': agreement.id,
          'title': agreement.title,
          'openedBy': uid,
          'againstUid': agreement.otherId(uid),
          'participants': agreement.participants,
          'credits': agreement.credits,
          'reason': reason.value,
          'details': details.trim(),
          'status': DisputeStatus.open.value,
          'moderatorNote': null,
          'reviewedBy': null,
          'resolvedBy': null,
          'resolutionNote': null,
          'createdAt': now,
          'updatedAt': now,
        });
      });
    } on AppException {
      rethrow;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Moderatör: incele ----------

  Future<void> reviewDispute({
    required Dispute dispute,
    required String staffId,
    required String staffRole,
    required String note,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_disputes.doc(dispute.id), {
        'status': DisputeStatus.inReview.value,
        'moderatorNote': note.trim(),
        'reviewedBy': staffId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(_logs.doc(), _log(
        actorId: staffId,
        actorRole: staffRole,
        action: 'dispute_review',
        targetType: 'dispute',
        targetId: dispute.id,
        details: note.trim(),
      ));
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Admin: karar (T5) ----------

  /// refund true → kredi ödeyene iade, anlaşma cancelled.
  /// refund false → kredi hizmet verene aktarılır, anlaşma completed.
  Future<void> resolveDispute({
    required Dispute dispute,
    required String adminId,
    required bool refund,
    required String note,
  }) async {
    try {
      await _db.runTransaction((tx) async {
        final snap = await tx.get(_agreements.doc(dispute.agreementId));
        final data = snap.data();
        if (data == null) throw const AppException('Anlaşma bulunamadı.');
        final a = Agreement.fromMap(snap.id, data);
        if (a.status != AgreementStatus.disputed) {
          throw const AppException('Anlaşma uyuşmazlıkta değil.');
        }
        final now = FieldValue.serverTimestamp();
        final txId = '${a.id}_${refund ? 'refund' : 'transfer'}';

        tx.update(_disputes.doc(dispute.id), {
          'status': refund
              ? DisputeStatus.resolvedRefund.value
              : DisputeStatus.resolvedTransfer.value,
          'resolvedBy': adminId,
          'resolutionNote': note.trim(),
          'updatedAt': now,
        });
        if (refund) {
          tx.update(snap.reference, {
            'status': AgreementStatus.cancelled.value,
            'cancelledBy': adminId,
            'cancelReason': 'Uyuşmazlık kararıyla iade edildi',
            'updatedAt': now,
          });
          tx.set(_txs.doc(txId), {
            'type': TxType.refund.value,
            'amount': a.credits,
            'fromUid': null,
            'toUid': a.requesterId,
            'agreementId': a.id,
            'participants': a.participants,
            'description': 'Uyuşmazlık iadesi: ${a.title}',
            'createdBy': adminId,
            'createdAt': now,
          });
          tx.update(_wallets.doc(a.requesterId), {
            'balance': FieldValue.increment(a.credits),
            'blocked': FieldValue.increment(-a.credits),
            'lastTxId': txId,
            'updatedAt': now,
          });
        } else {
          tx.update(snap.reference, {
            'status': AgreementStatus.completed.value,
            'completedAt': now,
            'updatedAt': now,
          });
          tx.set(_txs.doc(txId), {
            'type': TxType.transfer.value,
            'amount': a.credits,
            'fromUid': a.requesterId,
            'toUid': a.providerId,
            'agreementId': a.id,
            'participants': a.participants,
            'description': 'Uyuşmazlık aktarımı: ${a.title}',
            'createdBy': adminId,
            'createdAt': now,
          });
          tx.update(_wallets.doc(a.requesterId), {
            'blocked': FieldValue.increment(-a.credits),
            'lastTxId': txId,
            'updatedAt': now,
          });
          tx.update(_wallets.doc(a.providerId), {
            'balance': FieldValue.increment(a.credits),
            'lastTxId': txId,
            'updatedAt': now,
          });
        }
        // İlan: iadede kapanır (iptal), aktarımda tamamlanır
        if (a.type == BidType.listing && a.listingId != null) {
          tx.update(_listings.doc(a.listingId), {
            'status': refund ? ListingStatus.cancelled.value : ListingStatus.completed.value,
            'updatedAt': now,
          });
        }
        tx.set(_logs.doc(), _log(
          actorId: adminId,
          actorRole: UserRole.admin.value,
          action: refund ? 'dispute_refund' : 'dispute_transfer',
          targetType: 'dispute',
          targetId: dispute.id,
          details: '${a.credits} kredi. ${note.trim()}',
        ));
      });
    } on AppException {
      rethrow;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // ---------- Şikâyetler ----------

  Stream<List<Report>> watchOpenReports() {
    return _reports
        .where('status', isEqualTo: ReportStatus.open.value)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map((d) => Report.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (a.createdAt ?? DateTime.now())
          .compareTo(b.createdAt ?? DateTime.now()));
      return list;
    });
  }

  Future<void> createReport({
    required String reporterId,
    required ReportTarget targetType,
    required String targetId,
    required String targetTitle,
    required ReportReason reason,
    required String details,
  }) async {
    try {
      final now = FieldValue.serverTimestamp();
      await _reports.add({
        'reporterId': reporterId,
        'targetType': targetType.value,
        'targetId': targetId,
        'targetTitle': targetTitle.length > 120 ? targetTitle.substring(0, 120) : targetTitle,
        'reason': reason.value,
        'details': details.trim(),
        'status': ReportStatus.open.value,
        'handledBy': null,
        'createdAt': now,
        'updatedAt': now,
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// resolved true → çözüldü, false → reddedildi. + admin_logs.
  Future<void> handleReport({
    required Report report,
    required String staffId,
    required String staffRole,
    required bool resolved,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_reports.doc(report.id), {
        'status': resolved ? ReportStatus.resolved.value : ReportStatus.dismissed.value,
        'handledBy': staffId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(_logs.doc(), _log(
        actorId: staffId,
        actorRole: staffRole,
        action: resolved ? 'report_resolve' : 'report_dismiss',
        targetType: report.targetType.value,
        targetId: report.targetId,
        details: '${report.reason.label}: ${report.targetTitle}',
      ));
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
