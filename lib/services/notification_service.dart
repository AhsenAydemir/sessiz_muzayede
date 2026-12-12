import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/app_notification.dart';
import 'firebase_error_mapper.dart';

/// notifications koleksiyonu. Bildirimi işlemi yapan kullanıcı yazar
/// (Cloud Functions yok); alıcı canlı dinler.
class NotificationService {
  NotificationService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreCollections.notifications);

  Stream<List<AppNotification>> watchMine(String uid) {
    return _col.where('toUid', isEqualTo: uid).snapshots().map((snap) {
      final list =
          snap.docs.map((d) => AppNotification.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  /// Bildirim gönder. Asıl işlem başarılı olduktan sonra çağrılır;
  /// bildirim yazılamazsa asıl işlem bozulmasın diye hata yutulur.
  Future<void> send({
    required String toUid,
    required String fromUid,
    required String type,
    required String title,
    required String body,
    required String route,
  }) async {
    if (toUid.isEmpty || toUid == fromUid) return;
    try {
      await _col.add({
        'toUid': toUid,
        'fromUid': fromUid,
        'type': type,
        'title': title,
        'body': body.length > 200 ? '${body.substring(0, 197)}...' : body,
        'route': route,
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Bildirim ikincil; sessizce geç
    }
  }

  Future<void> markRead(String id) async {
    try {
      await _col.doc(id).update({'isRead': true});
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> markAllRead(List<AppNotification> unread) async {
    if (unread.isEmpty) return;
    try {
      final batch = _db.batch();
      for (final n in unread) {
        batch.update(_col.doc(n.id), {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _col.doc(id).delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
