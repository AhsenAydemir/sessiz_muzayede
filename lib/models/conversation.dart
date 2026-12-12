import 'package:cloud_firestore/cloud_firestore.dart';

/// conversations/{a_b}: iki kullanıcı arasındaki birebir sohbet.
/// id, iki uid'nin alfabetik sırayla birleşimi → aynı ikili için tek sohbet.
class Conversation {
  Conversation({
    required this.id,
    required this.participants,
    required this.participantNames,
    required this.lastMessage,
    this.lastSenderId,
    this.unreadBy = const [],
    this.updatedAt,
  });

  final String id;
  final List<String> participants;
  final Map<String, String> participantNames;
  final String lastMessage;
  final String? lastSenderId;
  // Son mesajı henüz okumamış katılımcılar
  final List<String> unreadBy;
  final DateTime? updatedAt;

  static List<String> sortedPair(String a, String b) =>
      a.compareTo(b) < 0 ? [a, b] : [b, a];

  static String idFor(String a, String b) => sortedPair(a, b).join('_');

  String otherId(String uid) => participants.firstWhere((p) => p != uid, orElse: () => uid);
  String otherName(String uid) => participantNames[otherId(uid)] ?? 'Kullanıcı';
  bool isUnreadFor(String uid) => unreadBy.contains(uid);

  factory Conversation.fromMap(String id, Map<String, dynamic> map) {
    return Conversation(
      id: id,
      participants: List<String>.from(map['participants'] as List? ?? const []),
      participantNames: Map<String, String>.from(
          (map['participantNames'] as Map?)?.map((k, v) => MapEntry('$k', '$v')) ??
              const {}),
      lastMessage: map['lastMessage'] as String? ?? '',
      lastSenderId: map['lastSenderId'] as String?,
      unreadBy: List<String>.from(map['unreadBy'] as List? ?? const []),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
