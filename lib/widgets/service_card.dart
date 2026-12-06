import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/category_icons.dart';
import '../core/theme/app_theme.dart';
import '../models/service_offer.dart';
import '../providers/catalog_provider.dart';
import 'neo_box.dart';
import 'tag_chip.dart';

/// Hizmet kartı: kategori ikonu, başlık, kredi, açıklama, etiketler, alt butonlar.
class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, this.trailing, this.footer});

  final ServiceOffer service;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();
    final category = catalog.categoryById(service.categoryId);
    final skill = catalog.skillById(service.skillId);
    // Kategori sırası → sabit vurgu rengi
    final accent = AppColors.accentAt(category?.order ?? 0);

    return NeoBox(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: Icon(
                  CategoryIcons.of(category?.icon ?? 'other'),
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: AppSpacing.md - 4),
              Expanded(
                child: Text(service.title, style: theme.textTheme.titleMedium),
              ),
              const SizedBox(width: AppSpacing.sm),
              CreditPill(credits: service.credits),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.md - 4),
          Text(
            service.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          const SizedBox(height: AppSpacing.md - 4),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (category != null) TagChip(label: category.name),
              if (skill != null) TagChip(label: skill.name),
              TagChip(label: '${service.credits} saat'),
            ],
          ),
          if (!service.isActive) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Pasif: profilinde görünmüyor',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// Sarı kredi rozeti: "3 kredi".
class CreditPill extends StatelessWidget {
  const CreditPill({super.key, required this.credits});

  final int credits;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.toll_rounded, size: 16, color: AppColors.ink),
          const SizedBox(width: 4),
          Text(
            '$credits kredi',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
