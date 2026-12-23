import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/bid.dart';
import '../../models/listing.dart';
import '../../providers/bid_provider.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/bid_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// İlan sahibine (öğretmene) gelen kredi teklifleri. Teklifleri sadece ilan
/// sahibi görür; teklif verenler birbirinin tutarını göremez (kapalı teklif).
/// En yüksek teklif üstte; sahibi istediğini seçer.
class ListingBidsScreen extends StatefulWidget {
  const ListingBidsScreen({super.key, required this.listingId});

  final String listingId;

  @override
  State<ListingBidsScreen> createState() => _ListingBidsScreenState();
}

class _ListingBidsScreenState extends State<ListingBidsScreen> {
  late final Stream<List<Bid>> _bids;
  late final Stream<Listing?> _listing;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _uid = context.read<SessionProvider>().uid ?? '';
    _bids = context.read<BidProvider>().watchBidsForListing(widget.listingId, _uid);
    _listing = context.read<ListingProvider>().watchListing(widget.listingId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gelen teklifler')),
      body: StreamBuilder<Listing?>(
        stream: _listing,
        builder: (context, listingSnap) {
          final listing = listingSnap.data;
          return StreamBuilder<List<Bid>>(
            stream: _bids,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const ErrorView(message: 'Teklifler yüklenemedi.');
              }
              if (!snapshot.hasData) return const LoadingView();
              final bids = snapshot.data!;
              if (bids.isEmpty) {
                return const EmptyState(
                  icon: Icons.inbox_outlined,
                  title: 'Henüz teklif yok',
                  message: 'Teklifler geldikçe burada en yüksek kredi üstte sıralanır.',
                );
              }
              final active = bids.where((b) => b.isActive).length;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md + 4),
                    itemCount: bids.length + 1,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.md - 2),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return _Summary(
                          title: listing?.title ?? '',
                          total: bids.length,
                          active: active,
                        );
                      }
                      return BidTile(bid: bids[index - 1], viewerUid: _uid);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.title, required this.total, required this.active});

  final String title;
  final int total;
  final int active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty) Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '$total teklif, $active tanesi yanıt bekliyor. Bu tutarları sadece '
          'sen görüyorsun. Birini kabul edince diğerleri reddedilir.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
