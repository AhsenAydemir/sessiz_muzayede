import 'package:cloud_firestore/cloud_firestore.dart';

/// reviews/{agreementId}_{reviewerId}: tamamlanan anlaşma sonrası
/// değerlendirme. Her taraf bir kez yazar; değiştirilemez.
class Review {
  Review({
    required this.id,
    required this.agreementId,
    required this.reviewerId,
    required this.reviewerName,
    required this.revieweeId,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  final String id;
  final String agreementId;
  final String reviewerId;
  final String reviewerName;
  final String revieweeId;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  static String docId(String agreementId, String reviewerId) =>
      '${agreementId}_$reviewerId';

  factory Review.fromMap(String id, Map<String, dynamic> map) {
    return Review(
      id: id,
      agreementId: map['agreementId'] as String? ?? '',
      reviewerId: map['reviewerId'] as String? ?? '',
      reviewerName: map['reviewerName'] as String? ?? '',
      revieweeId: map['revieweeId'] as String? ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 0,
      comment: map['comment'] as String? ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// Bir kullanıcının puan özeti (istemcide hesaplanır).
class RatingSummary {
  const RatingSummary(this.average, this.count);

  final double average;
  final int count;

  factory RatingSummary.of(List<Review> reviews) {
    if (reviews.isEmpty) return const RatingSummary(0, 0);
    final total = reviews.fold<int>(0, (acc, r) => acc + r.rating);
    return RatingSummary(total / reviews.length, reviews.length);
  }
}
