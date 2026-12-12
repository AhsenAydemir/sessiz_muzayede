import 'package:cloud_firestore/cloud_firestore.dart';

/// conversations/{id}/messages/{id}: tek mesaj. Değiştirilemez.
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;
  // Sunucu saati gelene kadar null olabilir (gönderiliyor)
  final DateTime? createdAt;

  factory ChatMessage.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessage(
      id: id,
      senderId: map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
