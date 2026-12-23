import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/agreement.dart';
import '../models/app_notification.dart';
import '../models/review.dart';
import '../services/notification_service.dart';
import '../services/review_service.dart';

/// Değerlendirme yazma ve okuma.
class ReviewProvider extends ChangeNotifier {
  ReviewProvider(this._service, this._notifications);

  final ReviewService _service;
  final NotificationService _notifications;

  bool _isBusy = false;
  String? _errorMessage;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  Stream<List<Review>> watchReviewsOf(String uid) => _service.watchReviewsOf(uid);
  Stream<List<Review>> watchAllReviews() => _service.watchAllReviews();
  Stream<Review?> watchMyReview(String agreementId, String uid) =>
      _service.watchMyReview(agreementId, uid);

  Future<bool> create({
    required Agreement agreement,
    required String reviewerId,
    required int rating,
    required String comment,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _service.create(
        agreement: agreement,
        reviewerId: reviewerId,
        rating: rating,
        comment: comment,
      );
      await _notifications.send(
        toUid: agreement.otherId(reviewerId),
        fromUid: reviewerId,
        type: NotificationTypes.reviewNew,
        title: 'Yeni değerlendirme',
        body: '${agreement.nameOf(reviewerId)} seni $rating yıldızla değerlendirdi.',
        route: '/users/${agreement.otherId(reviewerId)}',
      );
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
