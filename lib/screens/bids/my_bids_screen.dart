import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../models/bid.dart';
import '../../providers/bid_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/bid_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// Teklifler: "Gönderdiklerim" (ilanlara tekliflerim + doğrudan taleplerim)
/// ve "Bana gelen" (ilanlarıma gelen teklifler + hizmetlerime gelen talepler).
class MyBidsScreen extends StatefulWidget {
  const MyBidsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<MyBidsScreen> createState() => _MyBidsScreenState();
}

class _MyBidsScreenState extends State<MyBidsScreen> {
  late final String _uid;
  late final Stream<List<Bid>> _sent;
  late final Stream<List<Bid>> _incoming;

  @override
  void initState() {
    super.initState();
    _uid = context.read<SessionProvider>().uid ?? '';
    final provider = context.read<BidProvider>();
    _sent = provider.watchSentBy(_uid);
    _incoming = provider.watchIncoming(_uid);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Teklifler'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Gönderdiklerim'), Tab(text: 'Bana gelen')],
          ),
        ),
        body: TabBarView(
          children: [
            _BidList(
              stream: _sent,
              uid: _uid,
              empty: const EmptyState(
                icon: Icons.send_outlined,
                title: 'Henüz teklif göndermedin',
                message: 'Keşfet\'teki ilanlara teklif verebilir ya da '
                    'profillerdeki hizmetleri krediyle talep edebilirsin.',
              ),
            ),
            _BidList(
              stream: _incoming,
              uid: _uid,
              empty: const EmptyState(
                icon: Icons.move_to_inbox_outlined,
                title: 'Sana gelen teklif yok',
                message: 'İlanlarına gelen teklifler ve hizmetlerine gelen '
                    'talepler burada toplanır.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BidList extends StatelessWidget {
  const _BidList({required this.stream, required this.uid, required this.empty});

  final Stream<List<Bid>> stream;
  final String uid;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Bid>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Teklifler yüklenemedi.');
        }
        if (!snapshot.hasData) return const LoadingView();
        // Aktifler üstte
        final bids = [...snapshot.data!]
          ..sort((a, b) => a.isActive == b.isActive ? 0 : (a.isActive ? -1 : 1));
        if (bids.isEmpty) return empty;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md + 4),
              itemCount: bids.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppSpacing.md - 2),
              itemBuilder: (context, index) {
                final bid = bids[index];
                final tile = BidTile(bid: bid, viewerUid: uid, showTitle: true);
                if (bid.type != BidType.listing || bid.listingId == null) return tile;
                // İlan teklifine dokununca ilan açılır
                return GestureDetector(
                  onTap: () =>
                      context.push(RoutePaths.listingDetailPath(bid.listingId!)),
                  child: tile,
                );
              },
            ),
          ),
        );
      },
    );
  }
}
