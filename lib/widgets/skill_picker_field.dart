import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/category_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/text_search.dart';
import '../models/skill.dart';
import '../providers/catalog_provider.dart';

/// "Ne öğretiyorsun?" alanı: tek seçim, aramalı. Kategori seçilen beceriden
/// gelir (kategori + beceri iki ayrı alan değil). Seçilince [onChanged]
/// beceriyi verir; kategori için skill.categoryId kullanılır.
class SkillPickerField extends FormField<String> {
  SkillPickerField({
    super.key,
    String? initialSkillId,
    required ValueChanged<Skill> onChanged,
    String label = 'Beceri',
  }) : super(
          initialValue: initialSkillId,
          validator: (v) => v == null ? 'Ne öğrettiğini seç' : null,
          builder: (state) {
            final context = state.context;
            final catalog = context.watch<CatalogProvider>();
            final skill =
                state.value == null ? null : catalog.skillById(state.value!);
            final category =
                skill == null ? null : catalog.categoryById(skill.categoryId);
            return InkWell(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: () async {
                final picked = await showSkillPickerSheet(context);
                if (picked == null) return;
                state.didChange(picked.id);
                onChanged(picked);
              },
              child: InputDecorator(
                isEmpty: skill == null,
                decoration: InputDecoration(
                  labelText: label,
                  hintText: 'Ara: gitar, matematik, Python...',
                  errorText: state.errorText,
                  prefixIcon: Icon(CategoryIcons.of(category?.icon ?? 'other')),
                  suffixIcon: const Icon(Icons.search),
                ),
                child: skill == null
                    ? null
                    : Text('${skill.name} · ${category?.name ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            );
          },
        );
}

/// Aramalı beceri listesi (alt sayfa). Yazdıkça beceri ve kategori adına göre
/// süzülür; her satırda kategori de yazar.
Future<Skill?> showSkillPickerSheet(BuildContext context) {
  return showModalBottomSheet<Skill>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _SkillPickerSheet(),
  );
}

class _SkillPickerSheet extends StatefulWidget {
  const _SkillPickerSheet();

  @override
  State<_SkillPickerSheet> createState() => _SkillPickerSheetState();
}

class _SkillPickerSheetState extends State<_SkillPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    // Aktif kategorilerin aktif becerileri, kategori sırasıyla
    final rows = <(Skill, String, String)>[];
    for (final c in catalog.activeCategories) {
      for (final s in catalog.skillsOf(c.id)) {
        if (matchesQuery('${s.name} ${c.name}', _query)) {
          rows.add((s, c.name, c.icon));
        }
      }
    }

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Ne öğretiyorsun? Ara...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: rows.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            'Bulunamadı. Kategorideki "Diğer" seçeneğini kullanabilirsin.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: rows.length,
                        itemBuilder: (context, i) {
                          final (skill, categoryName, icon) = rows[i];
                          return ListTile(
                            leading: Icon(CategoryIcons.of(icon)),
                            title: Text(skill.name),
                            subtitle: Text(categoryName),
                            onTap: () => Navigator.of(context).pop(skill),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
