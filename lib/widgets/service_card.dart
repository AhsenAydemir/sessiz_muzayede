import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/category_icons.dart';
import '../core/theme/app_theme.dart';
import '../models/service_offer.dart';
import '../providers/catalog_provider.dart';

/// Hizmet kartı: başlık, açıklama, kategori · beceri, kredi. Altına butonlar eklenebilir.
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
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    service.title,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _CreditPill(credits: service.credits),
                ?trailing,              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(CategoryIcons.of(category?.icon ?? 'other'),
                    size: 16, color: theme.colorScheme.outline),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${category?.name ?? '-'} · ${skill?.name ?? '-'}',
                    style: muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              service.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (!service.isActive) ...[
              const SizedBox(height: AppSpacing.sm),
              Text('Pasif — profilinde görünmüyor',
                  style: muted?.copyWith(fontStyle: FontStyle.italic)),
            ],
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.md),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

class _CreditPill extends StatelessWidget {
  const _CreditPill({required this.credits});

  final int credits;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$credits kredi · $credits saat',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: scheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
