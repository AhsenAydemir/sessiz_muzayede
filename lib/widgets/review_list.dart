import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_format.dart';
import '../models/review.dart';
import 'empty_state.dart';
import 'user_avatar.dart';

/// Yıldız satırı (1–5).
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.rating, this.size = 18});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : (rating >= i - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
            size: size,
            color: AppColors.orange,
          ),
      ],
    );
  }
}

/// Profildeki değerlendirmeler bölümü.
class ReviewList extends StatelessWidget {
  const ReviewList({super.key, required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return const EmptyState(
        icon: Icons.star_outline_rounded,
        title: 'Henüz değerlendirme yok',
        message: 'Tamamlanan anlaşmalardan sonra burada görünür.',
      );
    }
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final r in reviews.take(10))
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      UserAvatar(name: r.reviewerName, uid: r.reviewerId, radius: 16),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(r.reviewerName,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      StarRow(rating: r.rating.toDouble(), size: 16),
                    ],
                  ),
                  if (r.comment.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(r.comment),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Text(formatDate(r.createdAt), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
