import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router/route_paths.dart';
import '../core/theme/app_theme.dart';
import '../models/listing.dart';
import '../models/review.dart';
import '../providers/listing_provider.dart';
import '../providers/review_provider.dart';
import 'empty_state.dart';
import 'error_view.dart';
import 'listing_card.dart';
import 'loading_view.dart';
import 'review_list.dart';

// Profil bölümleri: İlanları, Değerlendirmeler.
// Hem Profil sekmesi (kendi profilim) hem başkasının profili kullanır.

/// İlanları: kullanıcının herkese açık, açık ilanları.
class ProfileListingsSection extends StatefulWidget {
  const ProfileListingsSection({super.key, required this.uid, required this.isMe});

  final String uid;
  final bool isMe;

  @override
  State<ProfileListingsSection> createState() => _ProfileListingsSectionState();
}

class _ProfileListingsSectionState extends State<ProfileListingsSection> {
  late final Stream<List<Listing>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ListingProvider>().watchPublicListingsOf(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Listing>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const ErrorView(message: 'İlanlar yüklenemedi.');
        }
        if (!snap.hasData) return const LinearProgressIndicator();
        final listings = snap.data!;
        if (listings.isEmpty) {
          return EmptyState(
            icon: Icons.campaign_outlined,
            title: widget.isMe ? 'Açık ilanın yok' : 'Açık ilanı yok',
            message: widget.isMe
                ? 'Öğrenmek ya da yaptırmak istediğin bir şey için ortadaki + ile ilan aç.'
                : null,
          );
        }
        return Column(
          children: [
            for (final l in listings) ...[
              ListingCard(
                listing: l,
                isMine: widget.isMe,
                onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}

/// Değerlendirmeler: ortalama puan + yorum listesi.
class ProfileReviewsSection extends StatefulWidget {
  const ProfileReviewsSection({super.key, required this.uid});

  final String uid;

  @override
  State<ProfileReviewsSection> createState() => _ProfileReviewsSectionState();
}

class _ProfileReviewsSectionState extends State<ProfileReviewsSection> {
  late final Stream<List<Review>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ReviewProvider>().watchReviewsOf(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Review>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const ErrorView(message: 'Değerlendirmeler yüklenemedi.');
        }
        if (!snap.hasData) return const LoadingView();
        final reviews = snap.data!;
        final summary = RatingSummary.of(reviews);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (summary.count > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    StarRow(rating: summary.average, size: 22),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${summary.average.toStringAsFixed(1)} '
                      '(${summary.count} değerlendirme)',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ReviewList(reviews: reviews),
          ],
        );
      },
    );
  }
}
