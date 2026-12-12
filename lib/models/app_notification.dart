import 'package:cloud_firestore/cloud_firestore.dart';

/// notifications/{id}: uygulama içi bildirim (FCM yok).
class AppNotification {
  AppNotification({
    required this.id,
    required this.toUid,
    required this.fromUid,
    required this.type,
    required this.title,
    required this.body,
    required this.route,
    required this.isRead,
    this.createdAt,
  });

  final String id;
  final String toUid;
  final String fromUid;
  final String type;
  final String title;
  final String body;
  // Dokununca gidilecek go_router yolu
  final String route;
  final bool isRead;
  final DateTime? createdAt;

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      toUid: map['toUid'] as String? ?? '',
      fromUid: map['fromUid'] as String? ?? '',
      type: map['type'] as String? ?? 'system',
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      route: map['route'] as String? ?? '/',
      isRead: map['isRead'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Bildirim türleri (database.txt 16).
class NotificationTypes {
  NotificationTypes._();

  static const String bidNew = 'bid_new';
  static const String directRequest = 'direct_request';
  static const String bidCountered = 'bid_countered';
  static const String bidAccepted = 'bid_accepted';
  static const String bidRejected = 'bid_rejected';
  static const String agreementCancelled = 'agreement_cancelled';
  static const String meetingPlanned = 'meeting_planned';
  static const String messageNew = 'message_new';
  static const String agreementCompleted = 'agreement_completed';
  static const String reviewNew = 'review_new';
  static const String disputeOpened = 'dispute_opened';
  static const String disputeResolved = 'dispute_resolved';
  static const String system = 'system';
}
