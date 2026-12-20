import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/catalog_provider.dart';

/// Kullanıcının beceri etiketleri (profil üst alanında, konum ve tarihin
/// yanında). Katalogda bulunmayan id'ler gösterilmez.
class SkillTags extends StatelessWidget {
  const SkillTags({
    super.key,
    required this.skillIds,
    this.alignment = WrapAlignment.start,
  });

  final List<String> skillIds;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final names = [
      for (final id in skillIds) ?catalog.skillById(id)?.name,
    ];
    if (names.isEmpty) return const SizedBox.shrink();
    return Wrap(
      alignment: alignment,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [for (final n in names) SkillTag(label: n)],
    );
  }
}

/// Tek beceri etiketi: limon zemin, ince mürekkep çerçeve.
class SkillTag extends StatelessWidget {
  const SkillTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lime,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      ),
    );
  }
}
