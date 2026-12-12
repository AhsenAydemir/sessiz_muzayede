import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../services/admin_service.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/neo_box.dart';

/// Admin istatistikleri: sayılar sunucuda count()/sum() ile hesaplanır.
class AdminStatsScreen extends StatefulWidget {
  const AdminStatsScreen({super.key});

  @override
  State<AdminStatsScreen> createState() => _AdminStatsScreenState();
}

class _AdminStatsScreenState extends State<AdminStatsScreen> {
  late Future<AdminStats> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AdminProvider>().fetchStats();
  }

  void _refresh() {
    setState(() => _future = context.read<AdminProvider>().fetchStats());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<AdminStats>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError || snapshot.data == null) {
            return ErrorView(
                message: 'İstatistikler alınamadı: ${snapshot.error}', onRetry: _refresh);
          }
          final s = snapshot.data!;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md + 4),
                children: [
                  _Group(title: 'Kullanıcılar', tiles: [
                    _Stat('Toplam kullanıcı', s.users, AppColors.blue),
                    _Stat('Askıdaki', s.bannedUsers, Colors.white),
                  ]),
                  _Group(title: 'İlanlar', tiles: [
                    _Stat('Toplam ilan', s.listings, AppColors.pink),
                    _Stat('Açık ilan', s.openListings, AppColors.lime),
                  ]),
                  _Group(title: 'Anlaşmalar', tiles: [
                    _Stat('Toplam', s.agreements, AppColors.yellow),
                    _Stat('Süren', s.ongoingAgreements, AppColors.lime),
                    _Stat('Tamamlanan', s.completedAgreements, AppColors.mint),
                    _Stat('İptal', s.cancelledAgreements, Colors.white),
                    _Stat('Uyuşmazlıkta', s.disputedAgreements, AppColors.orange),
                  ]),
                  _Group(title: 'Kredi', tiles: [
                    _Stat('Harcanabilir (toplam)', s.totalBalance, AppColors.yellow),
                    _Stat('Bloke (toplam)', s.totalBlocked, Colors.white),
                  ]),
                  _Group(title: 'Topluluk', tiles: [
                    _Stat('Değerlendirme', s.reviews, AppColors.mint),
                    _Stat('Açık şikâyet', s.openReports, AppColors.orange),
                  ]),
                  if (s.errors.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Alınamayan sayılar',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: AppSpacing.xs),
                            for (final e in s.errors)
                              SelectableText(e, style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Stat {
  const _Stat(this.label, this.value, this.color);

  final String label;
  final int? value;
  final Color color;
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.tiles});

  final String title;
  final List<_Stat> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 520 ? 3 : 2;
              const gap = AppSpacing.md - 4;
              final w = (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final t in tiles)
                    SizedBox(
                      width: w,
                      child: NeoBox(
                        color: t.color,
                        shadow: 3,
                        radius: AppRadius.md,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.value == null ? '–' : '${t.value}',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                    color: AppColors.ink, fontWeight: FontWeight.w700)),
                            Text(t.label, style: const TextStyle(color: AppColors.ink)),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
