import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../models/listing.dart';
import '../../providers/listing_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/loading_view.dart';

/// İlanlarım: Açık ve Geçmiş sekmeleri. Açılışta süresi geçenler
/// "süresi doldu" yapılır.
class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  late final Stream<List<Listing>> _stream;
  bool _expiredChecked = false;

  @override
  void initState() {
    super.initState();
    final uid = context.read<SessionProvider>().uid ?? '';
    _stream = context.read<ListingProvider>().watchListingsOf(uid);
  }

  void _expireOnce(List<Listing> mine) {
    if (_expiredChecked) return;
    _expiredChecked = true;
    // Build bitince çalışsın
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ListingProvider>().expireOverdue(mine);
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('İlanlarım'),
          bottom: const TabBar(tabs: [Tab(text: 'Açık'), Tab(text: 'Geçmiş')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(RoutePaths.listingNew),
          icon: const Icon(Icons.add),
          label: const Text('İlan ver'),
        ),
        body: StreamBuilder<List<Listing>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const ErrorView(message: 'İlanların yüklenemedi.');
            }
            if (!snapshot.hasData) return const LoadingView();
            final all = snapshot.data!;
            _expireOnce(all);
            final open = all
                .where((l) => l.status == ListingStatus.open && !l.isPastDeadline)
                .toList();
            final past = all.where((l) => !open.contains(l)).toList();
            return TabBarView(
              children: [
                _List(
                  listings: open,
                  empty: const EmptyState(
                    icon: Icons.campaign_outlined,
                    title: 'Açık ilanın yok',
                    message: 'Bildiğin bir şeyi öğretmek için ilan ver; '
                        'öğrenmek isteyenlerin teklifleri buraya gelir.',
                  ),
                ),
                _List(
                  listings: past,
                  empty: const EmptyState(
                    icon: Icons.history,
                    title: 'Geçmiş ilan yok',
                    message: 'İptal edilen, süresi dolan ve tamamlanan ilanların '
                        'burada durur.',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.listings, required this.empty});

  final List<Listing> listings;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (listings.isEmpty) return empty;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md + 4, AppSpacing.md, AppSpacing.md + 4, 96),
          itemCount: listings.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md - 2),
          itemBuilder: (context, index) {
            final l = listings[index];
            return ListingCard(
              listing: l,
              isMine: true,
              showStatus: true,
              onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
            );
          },
        ),
      ),
    );
  }
}
