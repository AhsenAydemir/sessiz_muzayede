import 'package:cloud_firestore/cloud_firestore.dart';

/// conversations/{id}/messages/{id}: tek mesaj. Gönderen 15 dakika içinde
/// düzenleyebilir; silince "silindi" olarak işaretlenir (metin şikâyet ve
/// inceleme için saklanır, arayüzde gösterilmez; 15. tur).
class ChatMessage {
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.createdAt,
    this.editedAt,
    this.deleted = false,
  });

  /// Silinen mesajın yerinde ve sohbet önizlemesinde görünen metin.
  static const String deletedText = 'Bu mesaj silindi';

  /// Gönderildikten sonra düzenlenebilecek süre (rules'ta da aynı).
  static const Duration editWindow = Duration(minutes: 15);

  final String id;
  final String senderId;
  final String text;
  // Sunucu saati gelene kadar null olabilir (gönderiliyor)
  final DateTime? createdAt;
  final DateTime? editedAt;
  final bool deleted;

  bool get isEdited => editedAt != null;

  /// Düzenleme süresi dolmadıysa ve silinmediyse true.
  bool get canEdit =>
      !deleted &&
      createdAt != null &&
      DateTime.now().difference(createdAt!) < editWindow;

  factory ChatMessage.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessage(
      id: id,
      senderId: map['senderId'] as String? ?? '',
      text: map['text'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      editedAt: (map['editedAt'] as Timestamp?)?.toDate(),
      deleted: map['deleted'] as bool? ?? false,
    );
  }
}
