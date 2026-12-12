import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_search.dart';
import '../../models/listing.dart';
import '../../models/skill_category.dart';
import '../../models/user_skill.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/user_skill_provider.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/search_field.dart';
import '../../widgets/section_title.dart';
import '../../widgets/square_icon_button.dart';
import '../../widgets/user_avatar.dart';

/// Hızlı filtreler. Aynı anda biri seçili olabilir (ya da hiçbiri).
enum ExploreFilter {
  forYou('Sana uygun'),
  fresh('Yeni'),
  cheap('3 krediye kadar'),
  // Teklif süresi 48 saatten az kalan açık ilanlar
  lastDays('Son 2 gün');

  const ExploreFilter(this.label);
  final String label;
}

/// Keşfet: başlık, arama, filtre çipleri, kategoriler ve canlı ilan akışı.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  late final Stream<List<Listing>> _listings;
  late final Stream<List<UserSkill>> _mySkills;

  String _query = '';
  ExploreFilter? _filter;
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    final uid = context.read<SessionProvider>().uid ?? '';
    _listings = context.read<ListingProvider>().watchOpenListings();
    _mySkills = context.read<UserSkillProvider>().watchSkillsOf(uid);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isFiltering =>
      _query.trim().isNotEmpty || _filter != null || _categoryId != null;

  void _clearAll() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = null;
      _categoryId = null;
    });
  }

  /// Arama + filtre + kategori uygulanmış liste (süresi geçenler hariç).
  List<Listing> _apply(List<Listing> all, List<UserSkill> mySkills, String? uid) {
    final catalog = context.read<CatalogProvider>();
    final now = DateTime.now();
    final mySkillIds = mySkills.map((s) => s.skillId).toSet();
    final myCategoryIds = mySkills.map((s) => s.categoryId).toSet();

    return all.where((l) {
      if (l.isPastDeadline) return false;
      if (_categoryId != null && l.categoryId != _categoryId) return false;
      switch (_filter) {
        case ExploreFilter.forYou:
          // Becerilerine uyan ve senin olmayan ilanlar
          if (l.ownerId == uid) return false;
          if (!mySkillIds.contains(l.skillId) &&
              !myCategoryIds.contains(l.categoryId)) {
            return false;
          }
        case ExploreFilter.fresh:
          if (now.difference(l.createdAt ?? now).inDays >= 3) return false;
        case ExploreFilter.cheap:
          if (l.maxCredits > 3) return false;
        case ExploreFilter.lastDays:
          if (l.expiresAt.difference(now).inHours > 48) return false;
        case null:
          break;
      }
      if (_query.trim().isEmpty) return true;
      final text = [
        l.title,
        l.description,
        l.ownerName,
        catalog.categoryById(l.categoryId)?.name ?? '',
        catalog.skillById(l.skillId)?.name ?? '',
      ].join(' ');
      return matchesQuery(text, _query);
    }).toList()
      ..sort((a, b) {
        // "Son 2 gün" filtresinde bitişe göre, diğerlerinde yeniye göre
        if (_filter == ExploreFilter.lastDays) {
          return a.expiresAt.compareTo(b.expiresAt);
        }
        return (b.createdAt ?? now).compareTo(a.createdAt ?? now);
      });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionProvider>();
    final catalog = context.watch<CatalogProvider>();
    final selectedCategory =
        _categoryId == null ? null : catalog.categoryById(_categoryId!);

    final user = session.appUser;
    final name = user?.displayName ?? '';

    return Scaffold(
      body: StreamBuilder<List<UserSkill>>(
        stream: _mySkills,
        builder: (context, skillSnap) {
          return StreamBuilder<List<Listing>>(
            stream: _listings,
            builder: (context, snapshot) {
              final mySkills = skillSnap.data ?? const <UserSkill>[];
              // Üst çubuk sayfayla birlikte kayar (aşağı kaydırınca gizlenir,
              // yukarı kaydırınca geri gelir)
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    floating: true,
                    snap: true,
                    toolbarHeight: 68,
                    titleSpacing: AppSpacing.md + 4,
                    title: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        UserAvatar(name: name, uid: session.uid, radius: 18),
                        const SizedBox(width: AppSpacing.sm + 2),
                        Flexible(
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      const CreditBadge(),
                      const NotificationBell(),
                      SquareIconButton(
                        icon: Icons.favorite_border,
                        tooltip: 'Favorilerim',
                        onPressed: () => context.push(RoutePaths.favorites),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Yeteneğini\nsahnede göster!',
                                  style: theme.textTheme.headlineLarge
                                      ?.copyWith(fontSize: 38)),
                              const SizedBox(height: AppSpacing.lg),
                              SearchField(
                                controller: _searchController,
                                onChanged: (v) => setState(() => _query = v),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _FilterChips(
                                selected: _filter,
                                onSelected: (f) =>
                                    setState(() => _filter = _filter == f ? null : f),
                              ),
                              if (selectedCategory != null) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: InputChip(
                                    label: Text(selectedCategory.name),
                                    avatar: Icon(CategoryIcons.of(selectedCategory.icon),
                                        size: 18),
                                    onDeleted: () => setState(() => _categoryId = null),
                                    deleteButtonTooltipMessage: 'Kategori filtresini kaldır',
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              if (!_isFiltering) ...[
                                const SectionTitle(title: 'Kategoriler'),
                                _CategoryArea(
                                  onTap: (c) => setState(() => _categoryId = c.id),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                              ],
                              ..._buildListings(context, snapshot, mySkills, session.uid),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<Widget> _buildListings(
    BuildContext context,
    AsyncSnapshot<List<Listing>> snapshot,
    List<UserSkill> mySkills,
    String? uid,
  ) {
    if (snapshot.hasError) {
      return [const ErrorView(message: 'İlanlar yüklenemedi. Bağlantını kontrol et.')];
    }
    if (!snapshot.hasData) {
      return [
        const Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final results = _apply(snapshot.data!, mySkills, uid);
    final title = _isFiltering ? '${results.length} ilan bulundu' : 'Açık ilanlar';
    final widgets = <Widget>[
      SectionTitle(
        title: title,
        action: _isFiltering
            ? TextButton(onPressed: _clearAll, child: const Text('Temizle'))
            : null,
      ),
    ];
    if (results.isEmpty) {
      widgets.add(EmptyState(
        icon: Icons.search_off_rounded,
        title: _isFiltering ? 'Bu aramaya uyan ilan yok' : 'Henüz açık ilan yok',
        message: _filter == ExploreFilter.forYou && mySkills.isEmpty
            ? 'Sana uygun ilanları görmek için önce Profil > Becerilerim\'den beceri ekle.'
            : 'İhtiyacın olan bir şey varsa ortadaki + ile ilk ilanı sen aç.',
      ));
      return widgets;
    }
    for (final l in results) {
      widgets
        ..add(ListingCard(
          listing: l,
          isMine: l.ownerId == uid,
          onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
        ))
        ..add(const SizedBox(height: AppSpacing.md - 2));
    }
    return widgets;
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final ExploreFilter? selected;
  final ValueChanged<ExploreFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ExploreFilter.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final f = ExploreFilter.values[index];
          return FilterChip(
            selected: selected == f,
            showCheckmark: false,
            label: Text(f.label),
            onSelected: (_) => onSelected(f),
          );
        },
      ),
    );
  }
}

class _CategoryArea extends StatelessWidget {
  const _CategoryArea({required this.onTap});

  final ValueChanged<SkillCategory> onTap;

  // Tüm kutular aynı yükseklikte (uzun adlar simetriyi bozmasın)
  static const double _tileHeight = 128;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    if (catalog.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (catalog.activeCategories.isEmpty) {
      return const EmptyState(
        icon: Icons.category_outlined,
        title: 'Henüz kategori yok',
        message: 'Admin panelinden katalog eklenince burada görünür.',
      );
    }
    final theme = Theme.of(context);
    final categories = catalog.activeCategories;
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
            for (final c in categories)
              SizedBox(
                width: itemWidth,
                height: _tileHeight,
                child: NeoBox(
                  color: AppColors.accentAt(c.order),
                  shadow: 3,
                  radius: AppRadius.md,
                  padding: const EdgeInsets.all(AppSpacing.md - 2),
                  onTap: () => onTap(c),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(CategoryIcons.of(c.icon), color: AppColors.ink, size: 26),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        c.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: AppColors.ink, height: 1.1),
                      ),
                      const SizedBox(height: 2),
                      Expanded(
                        child: Text(
                          catalog.skillsOf(c.id).map((s) => s.name).join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.ink),
                        ),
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
