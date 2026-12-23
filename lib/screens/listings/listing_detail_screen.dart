import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/constants/category_icons.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/bid.dart';
import '../../models/listing.dart';
import '../../providers/bid_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/bid_tile.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/credit_offer_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/report_sheet.dart';
import '../../widgets/credit_pill.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/tag_chip.dart';
import '../../widgets/user_avatar.dart';

/// İlan detayı. Sahibine (öğretmen) düzenle/iptal/sil/gelen teklifler,
/// diğerlerine kredi teklif et/favori,
/// moderatör ve admine gizle/göster.
class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  late final Stream<Listing?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ListingProvider>().watchListing(widget.listingId);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Listing?>(
      stream: _stream,
      builder: (context, snapshot) {
        final listing = snapshot.data;
        Widget body;
        if (snapshot.hasError ||
            (snapshot.connectionState == ConnectionState.active && listing == null)) {
          // Silinmiş ya da gizlenmiş (okuma izni yok)
          body = _NotFound(listingId: widget.listingId);
        } else if (listing == null) {
          body = const LoadingView();
        } else {
          body = _Content(listing: listing);
        }
        return Scaffold(appBar: AppBar(title: const Text('İlan')), body: body);
      },
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>();
    return EmptyState(
      icon: Icons.inventory_2_outlined,
      title: 'Bu ilan artık yayında değil',
      message: 'Sahibi silmiş ya da bir moderatör kaldırmış olabilir.',
      action: favorites.isFavorite(listingId)
          ? OutlinedButton(
              onPressed: () async {
                final error = await favorites.remove(listingId);
                if (!context.mounted) return;
                if (error != null) {
                  showAppSnackBar(context, error, isError: true);
                } else {
                  context.pop();
                }
              },
              child: const Text('Favorilerden çıkar'),
            )
          : null,
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionProvider>();
    final catalog = context.watch<CatalogProvider>();
    final category = catalog.categoryById(listing.categoryId);
    final skill = catalog.skillById(listing.skillId);
    final isMine = listing.ownerId == session.uid;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
          children: [
            NeoBox(
              color: AppColors.accentAt(category?.order ?? 0),
              shadow: 5,
              padding: const EdgeInsets.all(AppSpacing.lg - 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(CategoryIcons.of(category?.icon ?? 'other'),
                          color: AppColors.ink),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          category?.name ?? '',
                          style: const TextStyle(
                              color: AppColors.ink, fontWeight: FontWeight.w600),
                        ),
                      ),
                      ListingStatusChip(
                        status: listing.status,
                        isPastDeadline: listing.isPastDeadline,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    listing.title,
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(color: AppColors.ink),
                  ),
                  if (listing.isHidden) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Bu ilan bir moderatör tarafından gizlendi; akışta görünmüyor.',
                      style: TextStyle(color: AppColors.ink, fontStyle: FontStyle.italic),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CreditPill(credits: listing.minCredits, prefix: 'En az'),
                const TagChip(label: '1 saatlik görüşme'),
                if (skill != null) TagChip(label: skill.name),
                TagChip(label: formatTimeLeft(listing.expiresAt)),
                TagChip(label: 'Bitiş: ${formatDateTime(listing.expiresAt)}'),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Teklifler en az ${listing.minCredits} kredi olmalı. Teklifleri '
              'sadece ilanın sahibi görür ve birini seçer.',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(listing.description,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: ListTile(
                leading: UserAvatar(name: listing.ownerName, uid: listing.ownerId),
                title: Text(isMine ? 'Senin ilanın' : listing.ownerName,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${formatDate(listing.createdAt)} tarihinde açıldı'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    context.push(RoutePaths.publicProfilePath(listing.ownerId)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (isMine) _OwnerActions(listing: listing) else _VisitorActions(listing: listing),
            if (!isMine)
              Align(
                child: TextButton.icon(
                  onPressed: () => showReportSheet(
                    context,
                    targetType: ReportTarget.listing,
                    targetId: listing.id,
                    targetTitle: listing.title,
                  ),
                  icon: const Icon(Icons.flag_outlined, size: 18),
                  label: const Text('İlanı şikâyet et'),
                ),
              ),
            if (session.isStaff) ...[
              const SizedBox(height: AppSpacing.md),
              _StaffActions(listing: listing),
            ],
          ],
        ),
      ),
    );
  }
}

/// Sahibi: düzenle, iptal et, sil, teklifleri gör.
class _OwnerActions extends StatelessWidget {
  const _OwnerActions({required this.listing});

  final Listing listing;

  Future<void> _cancel(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'İlanı iptal et',
      message: 'İlan akıştan kalkar ve yeni teklif alamaz. '
          'İptal edilen ilanı sonra silebilirsin.',
      confirmLabel: 'İptal et',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final provider = context.read<ListingProvider>();
    final done = await provider.cancel(listing.id);
    if (!context.mounted) return;
    showAppSnackBar(context,
        done ? 'İlan iptal edildi.' : (provider.errorMessage ?? 'İptal edilemedi.'),
        isError: !done);
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'İlanı sil',
      message: '"${listing.title}" kalıcı olarak silinsin mi? Bu işlem geri alınamaz.',
      confirmLabel: 'Sil',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final provider = context.read<ListingProvider>();
    final done = await provider.delete(listing.id);
    if (!context.mounted) return;
    if (done) {
      showAppSnackBar(context, 'İlan silindi.');
      context.pop();
    } else {
      showAppSnackBar(context, provider.errorMessage ?? 'Silinemedi.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<ListingProvider>().isBusy;
    // Açık ve süresi geçmemişse düzenlenebilir (gizlenmiş olsa da)
    final canEdit = listing.status == ListingStatus.open && !listing.isPastDeadline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (listing.status == ListingStatus.open) ...[
          FilledButton.icon(
            onPressed: () => context.push(RoutePaths.listingBidsPath(listing.id)),
            icon: const Icon(Icons.inbox_outlined),
            label: const Text('Gelen teklifler'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (listing.status == ListingStatus.inAgreement && listing.agreementId != null) ...[
          FilledButton.icon(
            onPressed: () =>
                context.push(RoutePaths.agreementDetailPath(listing.agreementId!)),
            icon: const Icon(Icons.handshake_outlined),
            label: const Text('Anlaşmaya git'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (canEdit) ...[
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () => context.push(RoutePaths.listingEditPath(listing.id)),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('İlanı düzenle'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (listing.status == ListingStatus.open)
          TextButton(
            onPressed: busy ? null : () => _cancel(context),
            child: const Text('İlanı iptal et'),
          ),
        if (listing.canDelete)
          OutlinedButton.icon(
            onPressed: busy ? null : () => _delete(context),
            icon: const Icon(Icons.delete_outline),
            label: const Text('İlanı sil'),
          ),
      ],
    );
  }
}

/// Diğer kullanıcılar (öğrenmek isteyenler): favori + kredi teklif et;
/// teklif verdiyse durumu. Kredisi en az krediye yetmiyorsa buton kapalı.
class _VisitorActions extends StatefulWidget {
  const _VisitorActions({required this.listing});

  final Listing listing;

  @override
  State<_VisitorActions> createState() => _VisitorActionsState();
}

class _VisitorActionsState extends State<_VisitorActions> {
  late final Stream<Bid?> _myBid;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _uid = context.read<SessionProvider>().uid ?? '';
    _myBid = context.read<BidProvider>().watchMyListingBid(widget.listing.id, _uid);
  }

  Future<void> _placeBid(Bid? existing) async {
    final session = context.read<SessionProvider>();
    final provider = context.read<BidProvider>();
    final listing = widget.listing;
    final balance = context.read<WalletProvider>().wallet?.balance ?? 0;
    final ok = await showCreditOfferSheet(
      context,
      title: existing == null ? 'Teklif ver' : 'Yeniden teklif ver',
      subtitle: 'En az ${listing.minCredits} kredi. Kullanılabilir kredin: '
          '$balance. Teklifini sadece ${listing.ownerName} görür; kabul '
          'edilirse kredin bloke edilir.',
      submitLabel: 'Teklifi gönder',
      initialCredits: existing?.credits ?? listing.minCredits,
      minCredits: listing.minCredits,
      messageHint: 'Seviyen, neyi öğrenmek istediğin, ne zaman müsait olduğun...',
      // Ödeyen teklif veren: kullanılabilir kredisini aşamaz
      validator: (credits) => credits > balance
          ? 'Kredin yetmiyor: $credits kredi teklif etmek için $balance kredin var.'
          : null,
      onSubmit: (credits, message) => provider.placeListingBid(
        listing: listing,
        bidderId: _uid,
        bidderName: session.appUser?.displayName ?? '',
        credits: credits,
        message: message,
        existing: existing,
      ),
    );
    if (ok && mounted) showAppSnackBar(context, 'Teklifin gönderildi.');
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final favorites = context.watch<FavoriteProvider>();
    final isFav = favorites.isFavorite(listing.id);
    final balance = context.watch<WalletProvider>().wallet?.balance ?? 0;
    final canAfford = balance >= listing.minCredits;
    return StreamBuilder<Bid?>(
      stream: _myBid,
      builder: (context, snapshot) {
        final bid = snapshot.data;
        // Geri çekilmiş teklif yenilenebilir; diğer durumlarda kart gösterilir
        final canBid = listing.isOpenNow &&
            (bid == null || bid.status == BidStatus.withdrawn);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (bid != null && bid.status != BidStatus.withdrawn) ...[
              Text('Teklifin', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              BidTile(bid: bid, viewerUid: _uid, minCredits: listing.minCredits),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                    onPressed: () async {
                      final error = await favorites.toggle(listing);
                      if (error != null && context.mounted) {
                        showAppSnackBar(context, error, isError: true);
                      }
                    },
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
                    label: Text(isFav ? 'Favoride' : 'Favori'),
                  ),
                ),
                if (bid == null || bid.status == BidStatus.withdrawn) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                      onPressed: canBid && canAfford ? () => _placeBid(bid) : null,
                      icon: const Icon(Icons.gavel_rounded),
                      label: Text(!canBid
                          ? 'Teklife kapalı'
                          : canAfford
                              ? 'Teklif ver'
                              : 'Kredin yetmiyor'),
                    ),
                  ),
                ],
              ],
            ),
            if (canBid && !canAfford) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Bu ilana teklif vermek için en az ${listing.minCredits} kredin olmalı '
                '(şu an $balance). Kredi kazanmak için bildiğin bir şeyi öğreten '
                'bir ilan aç.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Moderatör / admin: gizle ya da göster (admin_logs'a yazılır).
class _StaffActions extends StatelessWidget {
  const _StaffActions({required this.listing});

  final Listing listing;

  Future<void> _toggle(BuildContext context) async {
    final hide = !listing.isHidden;
    final ok = await showConfirmDialog(
      context,
      title: hide ? 'İlanı gizle' : 'İlanı göster',
      message: hide
          ? 'İlan akıştan kalkar; sadece sahibi ve yetkililer görebilir. '
              'İşlem kayıtlara yazılır.'
          : 'İlan tekrar herkese görünür. İşlem kayıtlara yazılır.',
      confirmLabel: hide ? 'Gizle' : 'Göster',
      destructive: hide,
    );
    if (!ok || !context.mounted) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ListingProvider>();
    final done = await provider.setHidden(
      listing: listing,
      hidden: hide,
      actorId: session.uid!,
      actorRole: session.role.value,
    );
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      done
          ? (hide ? 'İlan gizlendi.' : 'İlan tekrar yayında.')
          : (provider.errorMessage ?? 'İşlem yapılamadı.'),
      isError: !done,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.shield_outlined),
        title: Text(listing.isHidden ? 'İlanı tekrar göster' : 'İlanı gizle'),
        subtitle: const Text('Moderasyon işlemi'),
        onTap: () => _toggle(context),
      ),
    );
  }
}
