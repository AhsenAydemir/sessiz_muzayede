import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/listing_filter.dart';
import '../../models/listing.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/search_field.dart';

/// Tüm açık ilanlar: arama, hızlı filtreler ve kategori seçimi.
/// Keşfet'ten "Tüm açık ilanlar", bir kategori ya da "Tümünü gör" ile açılır
/// (/listings?category=..&q=..).
class AllListingsScreen extends StatefulWidget {
  const AllListingsScreen({super.key, this.initialCategoryId, this.initialQuery});

  final String? initialCategoryId;
  final String? initialQuery;

  @override
  State<AllListingsScreen> createState() => _AllListingsScreenState();
}

class _AllListingsScreenState extends State<AllListingsScreen> {
  late final Stream<List<Listing>> _listings;
  late final TextEditingController _search;
  late String _query;
  String? _categoryId;
  ListingFilter? _filter;

  @override
  void initState() {
    super.initState();
    _listings = context.read<ListingProvider>().watchOpenListings();
    _query = widget.initialQuery ?? '';
    _search = TextEditingController(text: _query);
    _categoryId = widget.initialCategoryId;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    final uid = context.watch<SessionProvider>().uid;
    final category = _categoryId == null ? null : catalog.categoryById(_categoryId!);

    return Scaffold(
      appBar: AppBar(title: Text(category?.name ?? 'Tüm açık ilanlar')),
      body: StreamBuilder<List<Listing>>(
        stream: _listings,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const ErrorView(message: 'İlanlar yüklenemedi. Bağlantını kontrol et.');
          }
          if (!snapshot.hasData) return const LoadingView();
          final results = filterListings(
            all: snapshot.data!,
            catalog: catalog,
            query: _query,
            categoryId: _categoryId,
            filter: _filter,
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
                children: [
                  SearchField(
                    controller: _search,
                    hintText: 'İlanlarda ara',
                    onChanged: (v) => setState(() => _query = v),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Hızlı filtreler
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final f in ListingFilter.values)
                        FilterChip(
                          selected: _filter == f,
                          showCheckmark: false,
                          label: Text(f.label),
                          onSelected: (_) =>
                              setState(() => _filter = _filter == f ? null : f),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Kategori: yatay kaydırılır
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ChoiceChip(
                          label: const Text('Tüm kategoriler'),
                          selected: _categoryId == null,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _categoryId = null),
                        ),
                        for (final c in catalog.activeCategories) ...[
                          const SizedBox(width: AppSpacing.sm),
                          ChoiceChip(
                            avatar: Icon(CategoryIcons.of(c.icon), size: 18),
                            label: Text(c.name),
                            selected: _categoryId == c.id,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _categoryId = c.id),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('${results.length} ilan',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  if (results.isEmpty)
                    const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Uyan ilan yok',
                      message: 'Aramayı ya da filtreleri değiştir. Bildiğin bir şey '
                          'varsa ortadaki + ile sen ilan ver.',
                    )
                  else
                    for (final l in results) ...[
                      ListingCard(
                        listing: l,
                        isMine: l.ownerId == uid,
                        onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
                      ),
                      const SizedBox(height: AppSpacing.md - 2),
                    ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
