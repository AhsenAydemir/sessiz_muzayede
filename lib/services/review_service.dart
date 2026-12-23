import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/firestore_collections.dart';
import '../models/agreement.dart';
import '../models/review.dart';
import 'firebase_error_mapper.dart';

/// reviews koleksiyonu.
class ReviewService {
  ReviewService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestoreCollections.reviews);

  /// Tüm değerlendirmeler: kişi aramasında puana göre sıralamak için.
  Stream<List<Review>> watchAllReviews() {
    return _col.snapshots().map(
        (snap) => snap.docs.map((d) => Review.fromMap(d.id, d.data())).toList());
  }

  /// Bir kullanıcı hakkındaki değerlendirmeler (yeniden eskiye).
  Stream<List<Review>> watchReviewsOf(String uid) {
    return _col.where('revieweeId', isEqualTo: uid).snapshots().map((snap) {
      final list = snap.docs.map((d) => Review.fromMap(d.id, d.data())).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime.now())
          .compareTo(a.createdAt ?? DateTime.now()));
      return list;
    });
  }

  /// Bu anlaşma için benim yazdığım değerlendirme (yoksa null).
  Stream<Review?> watchMyReview(String agreementId, String uid) {
    return _col.doc(Review.docId(agreementId, uid)).snapshots().map((snap) {
      final data = snap.data();
      return data == null ? null : Review.fromMap(snap.id, data);
    });
  }

  Future<void> create({
    required Agreement agreement,
    required String reviewerId,
    required int rating,
    required String comment,
  }) async {
    try {
      await _col.doc(Review.docId(agreement.id, reviewerId)).set({
        'agreementId': agreement.id,
        'reviewerId': reviewerId,
        'reviewerName': agreement.nameOf(reviewerId),
        'revieweeId': agreement.otherId(reviewerId),
        'rating': rating,
        'comment': comment.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }
}
