import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import 'firebase_error_mapper.dart';

/// conversations ve messages alt koleksiyonu.
class ChatService {
  ChatService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _conversations =>
      _db.collection(FirestoreCollections.conversations);

  CollectionReference<Map<String, dynamic>> _messages(String convId) =>
      _conversations.doc(convId).collection(FirestoreCollections.messages);

  /// Benim sohbetlerim (yeniden eskiye, istemcide sıralı).
  Stream<List<Conversation>> watchMyConversations(String uid) {
    return _conversations.where('participants', arrayContains: uid).snapshots().map(
      (snap) {
        final list =
            snap.docs.map((d) => Conversation.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => (b.updatedAt ?? DateTime.now())
            .compareTo(a.updatedAt ?? DateTime.now()));
        return list;
      },
    );
  }

  Stream<Conversation?> watchConversation(String id) {
    return _conversations.doc(id).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : Conversation.fromMap(snap.id, data);
    });
  }

  /// Son 100 mesaj, en yeni en başta (ters liste için).
  Stream<List<ChatMessage>> watchMessages(String convId) {
    return _messages(convId)
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ChatMessage.fromMap(d.id, d.data())).toList());
  }

  /// Sohbet yoksa oluşturur, id'sini döner.
  Future<String> openConversation({
    required String myUid,
    required String myName,
    required String otherUid,
    required String otherName,
  }) async {
    final id = Conversation.idFor(myUid, otherUid);
    try {
      final ref = _conversations.doc(id);
      final snap = await ref.get();
      if (!snap.exists) {
        await ref.set({
          'participants': Conversation.sortedPair(myUid, otherUid),
          'participantNames': {myUid: myName, otherUid: otherName},
          'lastMessage': '',
          'lastSenderId': null,
          'unreadBy': <String>[],
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return id;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Mesaj + sohbet özeti tek batch'te.
  Future<void> send({
    required String convId,
    required String senderId,
    required String otherUid,
    required String text,
  }) async {
    try {
      final batch = _db.batch();
      final now = FieldValue.serverTimestamp();
      batch.set(_messages(convId).doc(), {
        'senderId': senderId,
        'text': text.trim(),
        'createdAt': now,
      });
      batch.update(_conversations.doc(convId), {
        'lastMessage': text.trim(),
        'lastSenderId': senderId,
        'unreadBy': [otherUid],
        'updatedAt': now,
      });
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Kendi mesajını düzenler (15 dakika içinde; rules da kontrol eder).
  /// Sohbetin son mesajıysa listedeki önizleme de güncellenir.
  Future<void> editMessage({
    required String convId,
    required String messageId,
    required String text,
    required bool isLatest,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_messages(convId).doc(messageId), {
        'text': text.trim(),
        'editedAt': FieldValue.serverTimestamp(),
      });
      if (isLatest) {
        batch.update(_conversations.doc(convId), {'lastMessage': text.trim()});
      }
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Kendi mesajını iki taraftan da siler: mesaj "silindi" işaretlenir,
  /// metin kayıt olarak kalır ama gösterilmez.
  Future<void> deleteMessage({
    required String convId,
    required String messageId,
    required bool isLatest,
  }) async {
    try {
      final batch = _db.batch();
      batch.update(_messages(convId).doc(messageId), {
        'deleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
      });
      if (isLatest) {
        batch.update(_conversations.doc(convId), {'lastMessage': ChatMessage.deletedText});
      }
      await batch.commit();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Sohbeti açınca "okunmadı" listesinden çıkar.
  Future<void> markRead(String convId, String uid) async {
    try {
      await _conversations.doc(convId).update({
        'unreadBy': FieldValue.arrayRemove([uid]),
      });
    } catch (_) {
      // Okundu bilgisi kritik değil
    }
  }
}
