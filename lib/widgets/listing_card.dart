import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/date_format.dart';
import '../models/listing.dart';
import '../providers/catalog_provider.dart';
import '../providers/favorite_provider.dart';
import 'app_snackbar.dart';
import 'neo_box.dart';
import 'credit_pill.dart';
import 'status_chip.dart';
import 'tag_chip.dart';
import 'user_avatar.dart';

/// İlan kartı: kategori etiketi, kalan süre, başlık, sahibi, kredi tavanı, favori.
class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.isMine = false,
    this.showStatus = false,
  });

  final Listing listing;
  final VoidCallback onTap;
  final bool isMine;
  // İlanlarım listesinde durum rozeti gösterilir
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();
    final category = catalog.categoryById(listing.categoryId);
    final skill = catalog.skillById(listing.skillId);
    final accent = AppColors.accentAt(category?.order ?? 0);

    final timeOrStatus = showStatus
        ? ListingStatusChip(
            status: listing.status,
            isPastDeadline: listing.isPastDeadline,
          )
        : Text(
            formatTimeLeft(listing.expiresAt),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          );

    return NeoBox(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // İlan sahibi solda: fotoğraf + ad, sağda kalan süre / durum
          Row(
            children: [
              UserAvatar(name: listing.ownerName, uid: listing.ownerId, radius: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  isMine ? 'Senin ilanın' : listing.ownerName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              timeOrStatus,
            ],
          ),
          const SizedBox(height: AppSpacing.md - 4),
          Text(
            listing.title,
            style: theme.textTheme.titleLarge?.copyWith(height: 1.15),
          ),
          const SizedBox(height: AppSpacing.md - 4),
          Row(
            children: [
              Flexible(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (category != null) TagChip(label: category.name, color: accent),
                    if (skill != null) TagChip(label: skill.name),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              CreditPill(credits: listing.minCredits, prefix: 'En az'),
              if (!isMine) FavoriteHeartButton(listing: listing),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartlarda ve ilan detayında aynı kalp butonu (favoriye ekle/çıkar).
class FavoriteHeartButton extends StatelessWidget {
  const FavoriteHeartButton({super.key, required this.listing, this.color});

  final Listing listing;
  // Boş kalbin rengi (renkli kutuda okunur olsun diye); doluysa hep kırmızı
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>();
    final isFav = favorites.isFavorite(listing.id);
    return IconButton(
      tooltip: isFav ? 'Favorilerden çıkar' : 'Favorilere ekle',
      icon: Icon(
        isFav ? Icons.favorite : Icons.favorite_border,
        color: isFav ? AppColors.heart : color,
      ),
      onPressed: () async {
        final error = await favorites.toggle(listing);
        if (error != null && context.mounted) {
          showAppSnackBar(context, error, isError: true);
        }
      },
    );
  }
}
