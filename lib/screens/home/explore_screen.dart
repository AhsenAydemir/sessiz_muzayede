import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../models/skill_category.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/search_field.dart';
import '../../widgets/section_title.dart';
import '../../widgets/square_icon_button.dart';

/// Keşfet: büyük başlık, arama, filtre çipleri, renkli kategori ızgarası.
/// İlan akışı Aşama 4'te bu ekrana eklenir.
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  void _soon(BuildContext context) {
    showAppSnackBar(context, 'İlan arama ve filtre Aşama 4\'te açılacak.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = context.watch<SessionProvider>().appUser?.displayName ?? '';
    final firstName = name.split(' ').first;
    final catalog = context.watch<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        title: Text(firstName.isEmpty ? 'Selam' : 'Selam $firstName',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500)),
        actions: [
          const CreditBadge(),
          SquareIconButton(
            icon: Icons.settings_outlined,
            tooltip: 'Ayarlar',
            onPressed: () => context.push(RoutePaths.settings),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
            children: [
              Text('Bildiğini ver,\nbilmediğini al.',
                  style: theme.textTheme.headlineLarge?.copyWith(fontSize: 38)),
              const SizedBox(height: AppSpacing.lg),
              SearchField(
                readOnly: true,
                onTap: () => _soon(context),
                onFilterTap: () => _soon(context),
              ),
              const SizedBox(height: AppSpacing.md),
              _FilterChips(onTap: () => _soon(context)),
              const SizedBox(height: AppSpacing.lg),
              const SectionTitle(title: 'Kategoriler'),
              if (catalog.isLoading)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (catalog.activeCategories.isEmpty)
                const EmptyState(
                  icon: Icons.category_outlined,
                  title: 'Henüz kategori yok',
                  message: 'Admin panelinden katalog eklenince burada görünür.',
                )
              else
                _CategoryGrid(
                  categories: catalog.activeCategories,
                  onTap: (_) => _soon(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const chips = <(String, bool)>[
      ('Sana uygun', true),
      ('Yeni', false),
      ('3 krediye kadar', false),
      ('Yakında biten', false),
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final (label, selected) = chips[index];
          return FilterChip(
            selected: selected,
            showCheckmark: false,
            label: Text(label),
            onSelected: (_) => onTap(),
          );
        },
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories, required this.onTap});

  final List<SkillCategory> categories;
  final ValueChanged<SkillCategory> onTap;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive: geniş ekranda 3 sütun
        final columns = constraints.maxWidth > 560 ? 3 : 2;
        const gap = AppSpacing.md - 4;
        final itemWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < categories.length; i++)
              SizedBox(
                width: itemWidth,
                child: NeoBox(
                  // Her kategori sırayla bir vurgu rengi alır
                  color: AppColors.accentAt(categories[i].order),
                  shadow: 3,
                  radius: AppRadius.md,
                  padding: const EdgeInsets.all(AppSpacing.md - 2),
                  onTap: () => onTap(categories[i]),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(CategoryIcons.of(categories[i].icon),
                          color: AppColors.ink, size: 26),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        categories[i].name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: AppColors.ink, height: 1.1),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        catalog
                            .skillsOf(categories[i].id)
                            .map((s) => s.name)
                            .join(', '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: AppColors.ink),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
