import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/dispute.dart';
import '../../models/listing.dart';
import '../../models/report.dart';
import '../../providers/listing_provider.dart';
import '../../providers/moderation_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/listing_card.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/service_card.dart';

/// Moderatör paneli: açık şikâyetler ve uyuşmazlıklar.
class ModeratorHomeScreen extends StatefulWidget {
  const ModeratorHomeScreen({super.key});

  @override
  State<ModeratorHomeScreen> createState() => _ModeratorHomeScreenState();
}

class _ModeratorHomeScreenState extends State<ModeratorHomeScreen> {
  late final Stream<List<Report>> _reports;
  late final Stream<List<Dispute>> _disputes;
  late final Stream<List<Listing>> _hidden;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ModerationProvider>();
    _reports = provider.watchOpenReports();
    _disputes = provider.watchActiveDisputes();
    _hidden = context.read<ListingProvider>().watchHiddenListings();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Moderatör paneli'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Şikâyetler'),
              Tab(text: 'Uyuşmazlıklar'),
              Tab(text: 'Gizli ilanlar'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ReportList(stream: _reports),
            _DisputeList(stream: _disputes),
            _HiddenListingList(stream: _hidden),
          ],
        ),
      ),
    );
  }
}

class _ReportList extends StatelessWidget {
  const _ReportList({required this.stream});

  final Stream<List<Report>> stream;

  Future<void> _handle(BuildContext context, Report r, bool resolved) async {
    final ok = await showConfirmDialog(
      context,
      title: resolved ? 'Şikâyeti çözüldü say' : 'Şikâyeti reddet',
      message: resolved
          ? 'Gerekli işlemi (ör. ilanı gizleme, kullanıcıyı askıya alma) '
              'yaptıysan çözüldü olarak kapat.'
          : 'Şikâyet yersizse kapat. İşlem kayıtlara yazılır.',
      confirmLabel: resolved ? 'Çözüldü' : 'Reddet',
    );
    if (!ok || !context.mounted) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ModerationProvider>();
    final done =
        await provider.handleReport(r, session.uid!, session.role.value, resolved);
    if (!context.mounted) return;
    showAppSnackBar(
        context, done ? 'Şikâyet kapatıldı.' : (provider.errorMessage ?? 'Hata.'),
        isError: !done);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Report>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const ErrorView(message: 'Şikâyetler yüklenemedi.');
        if (!snapshot.hasData) return const LoadingView();
        final reports = snapshot.data!;
        if (reports.isEmpty) {
          return const EmptyState(
            icon: Icons.flag_outlined,
            title: 'Açık şikâyet yok',
            message: 'Kullanıcıların şikâyetleri burada sırayla görünür.',
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: reports.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final r = reports[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${r.targetType.label}: ${r.targetTitle}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('${r.reason.label}, ${formatDateTime(r.createdAt)}',
                            style: Theme.of(context).textTheme.bodySmall),
                        if (r.details.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(r.details),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            if (r.targetRoute != null)
                              TextButton(
                                onPressed: () => context.push(r.targetRoute!),
                                child: const Text('İncele'),
                              ),
                            TextButton(
                              onPressed: () => _handle(context, r, false),
                              child: const Text('Reddet'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                              onPressed: () => _handle(context, r, true),
                              child: const Text('Çözüldü'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _DisputeList extends StatelessWidget {
  const _DisputeList({required this.stream});

  final Stream<List<Dispute>> stream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Dispute>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Uyuşmazlıklar yüklenemedi.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final disputes = snapshot.data!;
        if (disputes.isEmpty) {
          return const EmptyState(
            icon: Icons.gavel_rounded,
            title: 'Açık uyuşmazlık yok',
            message: 'Taraflar "Sorun var" dediğinde burada görünür.',
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: disputes.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final d = disputes[index];
                return Card(
                  child: ListTile(
                    title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${d.status.label}, ${d.reason.label}\n'
                        '${formatDateTime(d.createdAt)}'),
                    isThreeLine: true,
                    trailing: CreditPill(credits: d.credits),
                    onTap: () => context.push(RoutePaths.disputeDetailPath(d.id)),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Gizlenen ilanlar: ilanı aç ya da "Tekrar göster" (admin_logs'a yazılır).
class _HiddenListingList extends StatelessWidget {
  const _HiddenListingList({required this.stream});

  final Stream<List<Listing>> stream;

  Future<void> _unhide(BuildContext context, Listing listing) async {
    final ok = await showConfirmDialog(
      context,
      title: 'İlanı tekrar göster',
      message: '"${listing.title}" tekrar herkese görünecek. İşlem kayıtlara yazılır.',
      confirmLabel: 'Göster',
    );
    if (!ok || !context.mounted) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ListingProvider>();
    final done = await provider.setHidden(
      listing: listing,
      hidden: false,
      actorId: session.uid!,
      actorRole: session.role.value,
    );
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      done ? 'İlan tekrar yayında.' : (provider.errorMessage ?? 'İşlem yapılamadı.'),
      isError: !done,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Listing>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Gizli ilanlar yüklenemedi.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final listings = snapshot.data!;
        if (listings.isEmpty) {
          return const EmptyState(
            icon: Icons.visibility_off_outlined,
            title: 'Gizli ilan yok',
            message: 'Moderatörlerin gizlediği ilanlar burada listelenir.',
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: listings.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final l = listings[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListingCard(
                      listing: l,
                      showStatus: true,
                      onTap: () => context.push(RoutePaths.listingDetailPath(l.id)),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _unhide(context, l),
                        icon: const Icon(Icons.visibility_outlined),
                        label: const Text('Tekrar göster'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
