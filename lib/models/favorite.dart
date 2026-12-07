import 'package:cloud_firestore/cloud_firestore.dart';

/// favorites/{uid}_{listingId}: kullanıcının takip ettiği ilan.
class Favorite {
  Favorite({
    required this.id,
    required this.uid,
    required this.listingId,
    required this.listingTitle,
    this.createdAt,
  });

  final String id;
  final String uid;
  final String listingId;
  // İlan silinse bile listede adı görünsün diye kopya
  final String listingTitle;
  final DateTime? createdAt;

  static String docId(String uid, String listingId) => '${uid}_$listingId';

  factory Favorite.fromMap(String id, Map<String, dynamic> map) {
    return Favorite(
      id: id,
      uid: map['uid'] as String? ?? '',
      listingId: map['listingId'] as String? ?? '',
      listingTitle: map['listingTitle'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'uid': uid, 'listingId': listingId, 'listingTitle': listingTitle};
  }
}
