import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/dispute.dart';
import '../../providers/moderation_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/service_card.dart';

/// Uyuşmazlık detayı. Taraflar okur; moderatör incelemeye alır;
/// admin iade ya da aktarım kararı verir.
class DisputeDetailScreen extends StatefulWidget {
  const DisputeDetailScreen({super.key, required this.disputeId});

  final String disputeId;

  @override
  State<DisputeDetailScreen> createState() => _DisputeDetailScreenState();
}

class _DisputeDetailScreenState extends State<DisputeDetailScreen> {
  late final Stream<Dispute?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ModerationProvider>().watchDispute(widget.disputeId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Uyuşmazlık')),
      body: StreamBuilder<Dispute?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError ||
              (snapshot.connectionState == ConnectionState.active &&
                  snapshot.data == null)) {
            return const EmptyState(
              icon: Icons.gavel_rounded,
              title: 'Uyuşmazlık bulunamadı',
            );
          }
          final d = snapshot.data;
          if (d == null) return const LoadingView();
          return _Content(dispute: d);
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.dispute});

  final Dispute dispute;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = context.watch<SessionProvider>();
    final d = dispute;
    final color = switch (d.status) {
      DisputeStatus.open => AppColors.orange,
      DisputeStatus.inReview => AppColors.yellow,
      _ => AppColors.mint,
    };
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
          children: [
            NeoBox(
              color: color,
              shadow: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.status.label,
                      style: const TextStyle(
                          color: AppColors.ink, fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(d.title,
                      style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.ink)),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      CreditPill(credits: d.credits),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          d.isResolved ? 'Karar verildi' : 'Kredi bloke bekliyor',
                          style: const TextStyle(color: AppColors.ink),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _Field(label: 'Sebep', value: d.reason.label),
            _Field(label: 'Açıklama', value: d.details),
            _Field(label: 'Açılış', value: formatDateTime(d.createdAt)),
            if ((d.moderatorNote ?? '').isNotEmpty)
              _Field(label: 'Moderatör notu', value: d.moderatorNote!),
            if ((d.resolutionNote ?? '').isNotEmpty)
              _Field(label: 'Karar notu', value: d.resolutionNote!),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => context.push(RoutePaths.agreementDetailPath(d.agreementId)),
              icon: const Icon(Icons.handshake_outlined),
              label: const Text('Anlaşmayı aç'),
            ),
            if (!d.isResolved && session.isStaff) ...[
              const SizedBox(height: AppSpacing.lg),
              _StaffActions(dispute: d),
            ],
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// Moderatör: incelemeye al. Admin: iade / aktarım kararı.
class _StaffActions extends StatelessWidget {
  const _StaffActions({required this.dispute});

  final Dispute dispute;

  Future<String?> _askNote(BuildContext context, String title, String hint) {
    return showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(title: title, hint: hint),
    );
  }

  Future<void> _review(BuildContext context) async {
    final note = await _askNote(context, 'İncelemeye al', 'Taraflarla konuştun mu, ne gördün?');
    if (note == null || !context.mounted) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ModerationProvider>();
    final ok = await provider.reviewDispute(
        dispute, session.uid!, session.role.value, note);
    if (!context.mounted) return;
    showAppSnackBar(context,
        ok ? 'İncelemeye alındı.' : (provider.errorMessage ?? 'Kaydedilemedi.'),
        isError: !ok);
  }

  Future<void> _resolve(BuildContext context, bool refund) async {
    final note = await _askNote(
      context,
      refund ? 'Krediyi iade et' : 'Krediyi aktar',
      refund
          ? 'Neden ödeyene iade ediliyor?'
          : 'Neden hizmet verene aktarılıyor?',
    );
    if (note == null || !context.mounted) return;
    final session = context.read<SessionProvider>();
    final provider = context.read<ModerationProvider>();
    final ok = await provider.resolveDispute(dispute, session.uid!, refund, note);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok
          ? (refund ? 'Kredi iade edildi.' : 'Kredi aktarıldı.')
          : (provider.errorMessage ?? 'Karar kaydedilemedi.'),
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final busy = context.watch<ModerationProvider>().isBusy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Yetkili işlemleri', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (dispute.status == DisputeStatus.open)
          OutlinedButton.icon(
            onPressed: busy ? null : () => _review(context),
            icon: const Icon(Icons.manage_search),
            label: const Text('İncelemeye al'),
          ),
        if (session.isAdmin) ...[
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: busy ? null : () => _resolve(context, true),
            icon: const Icon(Icons.undo),
            label: Text('${dispute.credits} krediyi ödeyene iade et'),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton.icon(
            onPressed: busy ? null : () => _resolve(context, false),
            icon: const Icon(Icons.send_rounded),
            label: Text('${dispute.credits} krediyi hizmet verene aktar'),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              'Kredi kararını yönetici verir.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: 'Not',
          hintText: widget.hint,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
          onPressed: () {
            final text = _controller.text.trim();
            if (text.length < 5) {
              setState(() => _error = 'Kısa bir not yaz');
              return;
            }
            Navigator.of(context).pop(text);
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }
}
