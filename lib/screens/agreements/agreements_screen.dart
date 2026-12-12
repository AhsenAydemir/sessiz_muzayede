import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../models/agreement.dart';
import '../../providers/agreement_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/agreement_card.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/notification_bell.dart';

/// Anlaşmalar sekmesi: Süren / Biten.
class AgreementsScreen extends StatefulWidget {
  const AgreementsScreen({super.key});

  @override
  State<AgreementsScreen> createState() => _AgreementsScreenState();
}

class _AgreementsScreenState extends State<AgreementsScreen> {
  late final Stream<List<Agreement>> _stream;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    _uid = context.read<SessionProvider>().uid ?? '';
    _stream = context.read<AgreementProvider>().watchMyAgreements(_uid);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
      body: NestedScrollView(
        // Üst çubuk sayfayla birlikte kayar (ana sekmelerde ortak davranış)
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
          title: const Text('Anlaşmalar'),
          actions: const [CreditBadge(), NotificationBell(), SizedBox(width: AppSpacing.xs)],
          bottom: const TabBar(tabs: [Tab(text: 'Süren'), Tab(text: 'Biten')]),
          ),
        ],
        body: StreamBuilder<List<Agreement>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const ErrorView(message: 'Anlaşmalar yüklenemedi.');
            }
            if (!snapshot.hasData) return const LoadingView();
            final all = snapshot.data!;
            // Süresi dolan görüşmeler burada da kapatılır
            final provider = context.read<AgreementProvider>();
            for (final a in all.where((a) => a.isSessionOver)) {
              WidgetsBinding.instance.addPostFrameCallback((_) => provider.endIfOver(a));
            }
            final ongoing = all.where((a) => a.isOngoing).toList();
            final finished = all.where((a) => !a.isOngoing).toList();
            return TabBarView(
              children: [
                _List(
                  agreements: ongoing,
                  uid: _uid,
                  empty: const EmptyState(
                    icon: Icons.handshake_outlined,
                    title: 'Süren anlaşman yok',
                    message: 'Bir teklif kabul edildiğinde anlaşma burada başlar.',
                  ),
                ),
                _List(
                  agreements: finished,
                  uid: _uid,
                  empty: const EmptyState(
                    icon: Icons.history,
                    title: 'Biten anlaşma yok',
                    message: 'Tamamlanan ve iptal edilen anlaşmaların burada durur.',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.agreements, required this.uid, required this.empty});

  final List<Agreement> agreements;
  final String uid;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    if (agreements.isEmpty) return empty;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md + 4),
          itemCount: agreements.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.md - 2),
          itemBuilder: (context, index) {
            final a = agreements[index];
            return AgreementCard(
              agreement: a,
              viewerUid: uid,
              onTap: () => context.push(RoutePaths.agreementDetailPath(a.id)),
            );
          },
        ),
      ),
    );
  }
}
