import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/listing_filter.dart';
import '../../core/utils/people_search.dart';
import '../../models/app_user.dart';
import '../../models/listing.dart';
import '../../models/review.dart';
import '../../models/skill_category.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/review_provider.dart';
import '../../providers/session_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/review_list.dart';
import '../../widgets/search_field.dart';
import '../../widgets/section_title.dart';
import '../../widgets/square_icon_button.dart';
import '../../widgets/user_avatar.dart';

/// Keşfet: arama kutusu, altında "Tüm açık ilanlar" girişi ve kategoriler.
/// Arama yazılınca sonuçlar iki bölümde gelir: Kişiler (ada göre) ve İlanlar.
/// Kategoriye dokununca o kategorinin ilanları açılır (8. tur).
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // Aramada en fazla kaç sonuç gösterilir (devamı "Tümünü gör")
  static const int _maxPeople = 8;
  static const int _maxListings = 5;

  final _searchController = TextEditingController();
  late final Stream<List<Listing>> _listings;
  late final Stream<List<AppUser>> _users;
  late final Stream<List<Review>> _reviews;

  String _query = '';

  @override
  void initState() {
    super.initState();
    _listings = context.read<ListingProvider>().watchOpenListings();
    _users = context.read<UserService>().watchSearchableUsers();
    _reviews = context.read<ReviewProvider>().watchAllReviews();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isSearching => _query.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionProvider>();
    final name = session.appUser?.displayName ?? '';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Üst çubuk sayfayla birlikte kayar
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
                      SearchField(
                        controller: _searchController,
                        hintText: 'Beceri ya da kişi ara',
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_isSearching)
                        ..._buildSearchResults(context, session.uid)
                      else ...[
                        _AllListingsEntry(stream: _listings),
                        const SizedBox(height: AppSpacing.lg),
                        const SectionTitle(title: 'Kategoriler'),
                        _CategoryArea(
                          onTap: (c) => context.push(
                              RoutePaths.allListingsPath(categoryId: c.id)),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Arama sonuçları: önce Kişiler, sonra İlanlar.
  List<Widget> _buildSearchResults(BuildContext context, String? uid) {
    return [
      StreamBuilder<List<AppUser>>(
        stream: _users,
        builder: (context, userSnap) => StreamBuilder<List<Review>>(
          stream: _reviews,
          builder: (context, reviewSnap) {
            if (userSnap.hasError) {
              return const _SectionMessage('Kişiler yüklenemedi.');
            }
            if (!userSnap.hasData) return const LinearProgressIndicator();
            final people = searchPeople(
              users: userSnap.data!,
              reviews: reviewSnap.data ?? const [],
              query: _query,
              excludeUid: uid,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(title: 'Kişiler (${people.length})'),
                if (people.isEmpty)
                  const _SectionMessage('Bu ada uyan kişi yok.')
                else
                  Card(
                    child: Column(
                      children: [
                        for (final p in people.take(_maxPeople)) _PersonTile(person: p),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      StreamBuilder<List<Listing>>(
        stream: _listings,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const _SectionMessage('İlanlar yüklenemedi.');
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final results = filterListings(
            all: snapshot.data!,
            catalog: context.read<CatalogProvider>(),
            query: _query,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                title: 'İlanlar (${results.length})',
                action: results.length > _maxListings
                    ? TextButton(
                        onPressed: () => context
                            .push(RoutePaths.allListingsPath(query: _query)),
                        child: const Text('Tümünü gör'),
                      )
                    : null,
              ),
              if (results.isEmpty)
                const EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Bu aramaya uyan ilan yok',
                  message: 'Bildiğin bir şeyse ortadaki + ile sen ilan ver.',
                )
              else
                for (final l in results.take(_maxListings)) ...[
                  ListingCard(
                    listing: l,
                    isMine: l.ownerId == uid,
                    onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
                  ),
                  const SizedBox(height: AppSpacing.md - 2),
                ],
            ],
          );
        },
      ),
    ];
  }
}

/// "Tüm açık ilanlar" girişi: sayıyla birlikte, dokununca liste sayfası.
class _AllListingsEntry extends StatelessWidget {
  const _AllListingsEntry({required this.stream});

  final Stream<List<Listing>> stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Listing>>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.where((l) => !l.isPastDeadline).length;
        return NeoBox(
          color: AppColors.yellow,
          shadow: 4,
          padding: const EdgeInsets.all(AppSpacing.md),
          onTap: () => context.push(RoutePaths.allListings),
          child: Row(
            children: [
              const Icon(Icons.campaign_outlined, color: AppColors.ink, size: 28),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tüm açık ilanlar',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      count == null ? 'Yükleniyor...' : '$count ilan teklif bekliyor',
                      style: const TextStyle(color: AppColors.ink),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.ink),
            ],
          ),
        );
      },
    );
  }
}

/// Kişi satırı: fotoğraf, ad, şehir, puan. Dokununca profil.
class _PersonTile extends StatelessWidget {
  const _PersonTile({required this.person});

  final PersonResult person;

  @override
  Widget build(BuildContext context) {
    final u = person.user;
    final r = person.rating;
    return ListTile(
      leading: UserAvatar(name: u.displayName, uid: u.id),
      title: Text(u.displayName, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(u.city.isEmpty ? 'Şehir belirtilmemiş' : u.city),
      trailing: r.count == 0
          ? const Text('Yeni')
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StarRow(rating: r.average, size: 16),
                const SizedBox(width: 4),
                Text('${r.average.toStringAsFixed(1)} (${r.count})'),
              ],
            ),
      onTap: () => context.push(RoutePaths.publicProfilePath(u.id)),
    );
  }
}

class _SectionMessage extends StatelessWidget {
  const _SectionMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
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
