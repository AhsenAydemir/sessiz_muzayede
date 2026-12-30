import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../core/utils/geo_utils.dart';
import '../../core/utils/link_opener.dart';
import '../../models/agreement.dart';
import '../../models/review.dart';
import '../../providers/agreement_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/review_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/dispute_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/meeting_location_view.dart';
import '../../widgets/neo_box.dart';
import '../../widgets/review_list.dart';
import '../../widgets/review_sheet.dart';
import '../../widgets/credit_pill.dart';
import '../../widgets/session_countdown.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/tag_chip.dart';
import '../../widgets/user_avatar.dart';
import 'meeting_sheet.dart';

/// Anlaşma detayı: taraflar, bloke kredi, görüşme planı, "Hazırım",
/// geri sayım, erken bitirme ve iptal.
class AgreementDetailScreen extends StatefulWidget {
  const AgreementDetailScreen({super.key, required this.agreementId});

  final String agreementId;

  @override
  State<AgreementDetailScreen> createState() => _AgreementDetailScreenState();
}

class _AgreementDetailScreenState extends State<AgreementDetailScreen> {
  late final Stream<Agreement?> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<AgreementProvider>().watchAgreement(widget.agreementId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anlaşma')),
      body: StreamBuilder<Agreement?>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError ||
              (snapshot.connectionState == ConnectionState.active &&
                  snapshot.data == null)) {
            return const EmptyState(
              icon: Icons.handshake_outlined,
              title: 'Anlaşma bulunamadı',
              message: 'Bu anlaşmanın tarafı değilsin ya da anlaşma yok.',
            );
          }
          final a = snapshot.data;
          if (a == null) return const LoadingView();
          return _Content(agreement: a);
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.agreement});

  final Agreement agreement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final uid = context.watch<SessionProvider>().uid ?? '';
    final a = agreement;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md + 4, 0, AppSpacing.md + 4, AppSpacing.xl),
          children: [
            NeoBox(
              color: AppColors.blue,
              shadow: 5,
              padding: const EdgeInsets.all(AppSpacing.lg - 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const TagChip(label: 'İlandan', color: Colors.white),
                      const Spacer(),
                      AgreementStatusChip(status: a.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(a.title,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(color: AppColors.ink)),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      CreditPill(credits: a.credits),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '1 saatlik görüşme',
                        style: const TextStyle(
                            color: AppColors.ink, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _PartyTile(
              label: 'Teklifi veren',
              name: a.requesterName,
              uid: a.requesterId,
              isMe: a.requesterId == uid,
              ready: a.requesterReady,
              showReady: a.status == AgreementStatus.active && a.meetingType != null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _PartyTile(
              label: 'İlanın sahibi',
              name: a.providerName,
              uid: a.providerId,
              isMe: a.providerId == uid,
              ready: a.providerReady,
              showReady: a.status == AgreementStatus.active && a.meetingType != null,
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _openChat(context, a, uid),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Mesaj gönder'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              _creditText(a, uid),
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            ..._statusSection(context, a, uid),
          ],
        ),
      ),
    );
  }

  /// Gün ve saati konuşmak için karşı tarafla sohbet.
  Future<void> _openChat(BuildContext context, Agreement a, String uid) async {
    final chats = context.read<ChatProvider>();
    final id = await chats.open(
      myUid: uid,
      myName: a.nameOf(uid),
      otherUid: a.otherId(uid),
      otherName: a.otherName(uid),
    );
    if (!context.mounted) return;
    if (id == null) {
      showAppSnackBar(context, chats.errorMessage ?? 'Sohbet açılamadı.',
          isError: true);
      return;
    }
    context.push(RoutePaths.chatPath(id));
  }

  /// Kredi durumu, bakan kişiye göre ("senin hesabına", "kredin").
  String _creditText(Agreement a, String uid) {
    final iPay = a.requesterId == uid;
    switch (a.status) {
      case AgreementStatus.cancelled:
        return iPay
            ? '${a.credits} kredi hesabına iade edildi.'
            : '${a.credits} kredi ${a.requesterName} adlı kişiye iade edildi.';
      case AgreementStatus.completed:
        return iPay
            ? '${a.credits} kredi ${a.providerName} adlı kişiye aktarıldı.'
            : '${a.credits} kredi hesabına aktarıldı.';
      default:
        return iPay
            ? '${a.credits} kredin bloke. Görüşme bitip ikiniz de onaylayınca '
                '${a.providerName} adlı kişiye aktarılır.'
            : '${a.requesterName} adlı kişinin ${a.credits} kredisi bloke. Görüşme '
                'bitip ikiniz de onaylayınca senin hesabına aktarılır.';
    }
  }

  List<Widget> _statusSection(BuildContext context, Agreement a, String uid) {
    switch (a.status) {
      case AgreementStatus.active:
        return [
          _MeetingCard(agreement: a, uid: uid, editable: true),
          const SizedBox(height: AppSpacing.lg),
          if (a.meetingType != null) _ReadyButton(agreement: a, uid: uid),
          const SizedBox(height: AppSpacing.md),
          _CancelButton(agreement: a, uid: uid),
        ];
      case AgreementStatus.inSession:
        return [
          _SessionBox(agreement: a),
          const SizedBox(height: AppSpacing.lg),
          _MeetingCard(agreement: a, uid: uid, editable: false),
        ];
      case AgreementStatus.delivered:
        return [_ApproveSection(agreement: a, uid: uid)];
      case AgreementStatus.completed:
        return [_CompletedSection(agreement: a, uid: uid)];
      case AgreementStatus.cancelled:
        final by = a.cancelledBy == null ? '' : a.nameOf(a.cancelledBy!);
        return [
          _InfoBox(
            color: Colors.white,
            icon: Icons.block,
            title: by.isEmpty ? 'Anlaşma iptal edildi' : '$by anlaşmayı iptal etti',
            message: (a.cancelReason ?? '').isEmpty ? null : 'Sebep: ${a.cancelReason}',
          ),
        ];
      case AgreementStatus.disputed:
        return [
          _InfoBox(
            color: AppColors.orange,
            icon: Icons.gavel_rounded,
            title: 'Uyuşmazlık inceleniyor',
            message: '${a.credits} kredi bloke kalır. Yönetici iade ya da aktarım '
                'kararı verince bildirim gelir.',
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => context.push(RoutePaths.disputeDetailPath(a.id)),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Uyuşmazlığı gör'),
          ),
        ];
    }
  }
}

class _PartyTile extends StatelessWidget {
  const _PartyTile({
    required this.label,
    required this.name,
    required this.uid,
    required this.isMe,
    required this.ready,
    required this.showReady,
  });

  final String label;
  final String name;
  final String uid;
  final bool isMe;
  final bool ready;
  final bool showReady;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: UserAvatar(name: name, uid: uid),
        title: Text(isMe ? '$name (sen)' : name,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(label),
        trailing: showReady
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    ready ? Icons.check_circle : Icons.schedule,
                    color: ready ? Colors.green.shade700 : null,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(ready ? 'Hazır' : 'Bekleniyor'),
                ],
              )
            : const Icon(Icons.chevron_right),
        onTap: () => context.push(RoutePaths.publicProfilePath(uid)),
      ),
    );
  }
}

/// Görüşme bilgisi kartı (şekil, bağlantı/yer, tarih). Sadece ilan sahibi
/// (providerId) planlar ve düzenler; teklifi veren görür, uymazsa mesajlaşır.
class _MeetingCard extends StatelessWidget {
  const _MeetingCard({required this.agreement, required this.uid, required this.editable});

  final Agreement agreement;
  final String uid;
  final bool editable;

  bool get _isListingOwner => agreement.providerId == uid;

  Future<void> _edit(BuildContext context) async {
    final ok = await showMeetingSheet(context, agreement);
    if (ok && context.mounted) showAppSnackBar(context, 'Görüşme bilgisi kaydedildi.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = agreement;
    if (a.meetingType == null) {
      return NeoBox(
        color: AppColors.yellow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_isListingOwner ? 'Görüşmeyi planla' : 'Görüşme henüz planlanmadı',
                style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _isListingOwner
                  ? 'Online ise Meet bağlantısını, yüz yüze ise haritadan buluşma yerini ve '
                      'görüşmenin tarih-saatini ekle. Uymazsa ${a.requesterName} ile mesajlaşıp '
                      'sonra düzenleyebilirsin.'
                  : '${a.providerName} görüşmenin bağlantısını ve zamanını ekleyince '
                      'burada görünür. Zaman uymazsa yukarıdan mesajlaşın.',
              style: const TextStyle(color: AppColors.ink),
            ),
            if (_isListingOwner) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.event_available_outlined),
                label: const Text('Görüşmeyi planla'),
              ),
            ],
          ],
        ),
      );
    }
    final isOnline = a.meetingType == MeetingType.online;
    return NeoBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isOnline ? Icons.videocam_outlined : Icons.place_outlined),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text('${a.meetingType!.label} görüşme',
                    style: theme.textTheme.titleMedium),
              ),
              if (editable && _isListingOwner)
                TextButton(onPressed: () => _edit(context), child: const Text('Düzenle')),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isOnline && a.meetingLink != null) ...[
            SelectableText(a.meetingLink!, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: () => openExternalLink(context, a.meetingLink!),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Bağlantıyı aç'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  onPressed: () => copyToClipboard(context, a.meetingLink!),
                  icon: const Icon(Icons.copy),
                  label: const Text('Kopyala'),
                ),
              ],
            ),
          ],
          if (!isOnline) ...[
            if (a.meetingPlace != null) ...[
              Text(a.meetingPlace!, style: theme.textTheme.bodyLarge),
              const SizedBox(height: AppSpacing.sm),
            ],
            // 14. tur: haritada seçilen nokta, uygulama içi harita + yol tarifi
            if (a.meetingGeo != null)
              MeetingLocationView(point: latLngFromGeo(a.meetingGeo!))
            // v1.1.0'da Haritalar bağlantısıyla planlanmış eski görüşmeler
            else if (a.meetingLink != null)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: () => openExternalLink(context, a.meetingLink!),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Haritada aç'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                    onPressed: () => copyToClipboard(context, a.meetingLink!),
                    icon: const Icon(Icons.copy),
                    label: const Text('Kopyala'),
                  ),
                ],
              ),
          ],
          if (a.meetingAt != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Görüşme zamanı: ${formatDateTime(a.meetingAt)} (1 saat)',
                style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// "Hazırım" / "Hazır değilim".
class _ReadyButton extends StatelessWidget {
  const _ReadyButton({required this.agreement, required this.uid});

  final Agreement agreement;
  final String uid;

  Future<void> _toggle(BuildContext context, bool ready) async {
    final provider = context.read<AgreementProvider>();
    final ok = await provider.setReady(agreement, uid, ready);
    if (!context.mounted) return;
    if (!ok) {
      showAppSnackBar(context, provider.errorMessage ?? 'İşlem yapılamadı.',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = context.watch<AgreementProvider>().isBusy;
    final iAmReady = agreement.isReady(uid);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'İkiniz de "Hazırım" deyince 1 saatlik sayaç başlar. '
          'Süre dolunca görüşme kendiliğinden biter.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (iAmReady)
          OutlinedButton.icon(
            onPressed: busy ? null : () => _toggle(context, false),
            icon: const Icon(Icons.undo),
            label: const Text('Hazır değilim'),
          )
        else
          FilledButton.icon(
            onPressed: busy ? null : () => _toggle(context, true),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Hazırım'),
          ),
      ],
    );
  }
}

/// Görüşme sürerken: geri sayım + erken bitir.
class _SessionBox extends StatelessWidget {
  const _SessionBox({required this.agreement});

  final Agreement agreement;

  Future<void> _endEarly(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Görüşmeyi bitir',
      message: 'Sayaç durur ve görüşme biter. Kredi aktarımı için ikinizin '
          'de onayı gerekecek.',
      confirmLabel: 'Bitir',
    );
    if (!ok || !context.mounted) return;
    final provider = context.read<AgreementProvider>();
    final done = await provider.endSession(agreement.id);
    if (!context.mounted) return;
    showAppSnackBar(context,
        done ? 'Görüşme bitti.' : (provider.errorMessage ?? 'Bitirilemedi.'),
        isError: !done);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final endsAt = agreement.sessionEndsAt;
    return NeoBox(
      color: AppColors.lime,
      shadow: 5,
      padding: const EdgeInsets.all(AppSpacing.lg - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Görüşme sürüyor',
              style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink)),
          const SizedBox(height: AppSpacing.sm),
          if (endsAt == null)
            const Text('Sayaç başlatılıyor...', style: TextStyle(color: AppColors.ink))
          else ...[
            SessionCountdown(
              endsAt: endsAt,
              onFinished: () =>
                  context.read<AgreementProvider>().endIfOver(agreement),
              style: theme.textTheme.displaySmall?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text('Bitiş: ${formatDateTime(endsAt)}',
                style: const TextStyle(color: AppColors.ink)),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              backgroundColor: Colors.white,
            ),
            onPressed: () => _endEarly(context),
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Görüşmeyi bitir'),
          ),
          _ProblemButton(
            agreement: agreement,
            uid: context.watch<SessionProvider>().uid ?? '',
          ),
        ],
      ),
    );
  }
}

/// Görüşme bitti: iki taraf da onaylar, ikinci onayda kredi aktarılır.
class _ApproveSection extends StatelessWidget {
  const _ApproveSection({required this.agreement, required this.uid});

  final Agreement agreement;
  final String uid;

  Future<void> _approve(BuildContext context) async {
    final a = agreement;
    final otherApproved =
        a.isRequester(uid) ? a.providerApproved : a.requesterApproved;
    final ok = await showConfirmDialog(
      context,
      title: 'Görüşmeyi onayla',
      message: () {
        // Kredinin gideceği yer bakan kişiye göre: "senin hesabına" ya da ad
        final target = a.providerId == uid
            ? 'senin hesabına'
            : '${a.providerName} adlı kişiye';
        return otherApproved
            ? 'Onaylarsan ${a.credits} kredi $target aktarılır. Bu işlem geri alınamaz.'
            : 'Görüşmenin yapıldığını onaylıyorsun. Karşı taraf da onaylayınca '
                '${a.credits} kredi $target aktarılır.';
      }(),
      confirmLabel: 'Onayla',
    );
    if (!ok || !context.mounted) return;
    final provider = context.read<AgreementProvider>();
    final done = await provider.approve(a, uid);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      done
          ? (otherApproved ? 'Anlaşma tamamlandı, kredi aktarıldı.' : 'Onayın kaydedildi.')
          : (provider.errorMessage ?? 'Onaylanamadı.'),
      isError: !done,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = agreement;
    final busy = context.watch<AgreementProvider>().isBusy;
    final iApproved = a.isRequester(uid) ? a.requesterApproved : a.providerApproved;
    Widget row(String name, bool approved) => Row(
          children: [
            Icon(approved ? Icons.check_circle : Icons.schedule,
                color: approved ? Colors.green.shade700 : AppColors.ink, size: 20),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text('$name: ${approved ? 'onayladı' : 'onay bekleniyor'}',
                  style: const TextStyle(color: AppColors.ink)),
            ),
          ],
        );
    return NeoBox(
      color: AppColors.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Görüşme bitti',
              style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink)),
          if (a.deliveredAt != null)
            Text('${formatDateTime(a.deliveredAt)} tarihinde bitti.',
                style: const TextStyle(color: AppColors.ink)),
          const SizedBox(height: AppSpacing.md),
          row(a.requesterName, a.requesterApproved),
          const SizedBox(height: AppSpacing.xs),
          row(a.providerName, a.providerApproved),
          const SizedBox(height: AppSpacing.md),
          if (!iApproved)
            FilledButton.icon(
              onPressed: busy ? null : () => _approve(context),
              icon: const Icon(Icons.verified_outlined),
              label: const Text('Görüşmeyi onayla'),
            )
          else
            const Text('Onayını verdin. Karşı tarafın onayı bekleniyor.',
                style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          _ProblemButton(agreement: a, uid: uid),
        ],
      ),
    );
  }
}

/// Tamamlandı: aktarım bilgisi + değerlendirme.
class _CompletedSection extends StatefulWidget {
  const _CompletedSection({required this.agreement, required this.uid});

  final Agreement agreement;
  final String uid;

  @override
  State<_CompletedSection> createState() => _CompletedSectionState();
}

class _CompletedSectionState extends State<_CompletedSection> {
  late final Stream<Review?> _myReview;

  @override
  void initState() {
    super.initState();
    _myReview = context
        .read<ReviewProvider>()
        .watchMyReview(widget.agreement.id, widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.agreement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InfoBox(
          color: AppColors.mint,
          icon: Icons.celebration_outlined,
          title: 'Anlaşma tamamlandı',
          message: a.completedAt == null
              ? null
              : '${formatDateTime(a.completedAt)} tarihinde ${a.credits} kredi aktarıldı.',
        ),
        const SizedBox(height: AppSpacing.md),
        StreamBuilder<Review?>(
          stream: _myReview,
          builder: (context, snapshot) {
            if (!snapshot.hasData && snapshot.connectionState != ConnectionState.active) {
              return const SizedBox.shrink();
            }
            final review = snapshot.data;
            if (review != null) {
              return Card(
                child: ListTile(
                  leading: StarRow(rating: review.rating.toDouble()),
                  title: const Text('Değerlendirmen'),
                  subtitle: review.comment.isEmpty ? null : Text(review.comment),
                ),
              );
            }
            return FilledButton.icon(
              onPressed: () async {
                final ok = await showReviewSheet(context,
                    agreement: a, reviewerId: widget.uid);
                if (ok && context.mounted) {
                  showAppSnackBar(context, 'Değerlendirmen kaydedildi.');
                }
              },
              icon: const Icon(Icons.star_outline_rounded),
              label: const Text('Değerlendir'),
            );
          },
        ),
      ],
    );
  }
}

/// "Sorun var": uyuşmazlık açar (görüşme sırasında ya da bittikten sonra).
class _ProblemButton extends StatelessWidget {
  const _ProblemButton({required this.agreement, required this.uid});

  final Agreement agreement;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: AppColors.ink),
      onPressed: () async {
        final ok = await showDisputeSheet(context, agreement: agreement, uid: uid);
        if (ok && context.mounted) {
          showAppSnackBar(context, 'Sorun bildirildi. Kredi karar verilene kadar bloke.');
        }
      },
      icon: const Icon(Icons.report_gmailerrorred_outlined),
      label: const Text('Sorun var'),
    );
  }
}

/// İptal: sebep sorulur, kredi iade edilir.
class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.agreement, required this.uid});

  final Agreement agreement;
  final String uid;

  Future<void> _cancel(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelDialog(),
    );
    if (reason == null || !context.mounted) return;
    final provider = context.read<AgreementProvider>();
    final ok = await provider.cancel(agreement, uid, reason);
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok
          ? 'Anlaşma iptal edildi, ${agreement.credits} kredi iade edildi.'
          : (provider.errorMessage ?? 'İptal edilemedi.'),
      isError: !ok,
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<AgreementProvider>().isBusy;
    return TextButton.icon(
      onPressed: busy ? null : () => _cancel(context),
      icon: const Icon(Icons.close),
      label: const Text('Anlaşmayı iptal et'),
    );
  }
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Anlaşmayı iptal et'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bloke kredi hizmet alana iade edilir. Bu işlem geri alınamaz.'),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            maxLength: 300,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Sebep', errorText: _error),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
            minimumSize: const Size(88, 40),
          ),
          onPressed: () {
            final text = _controller.text.trim();
            if (text.length < 3) {
              setState(() => _error = 'Kısa bir sebep yaz');
              return;
            }
            Navigator.of(context).pop(text);
          },
          child: const Text('İptal et'),
        ),
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.color,
    required this.icon,
    required this.title,
    this.message,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NeoBox(
      color: color,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.ink),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: theme.textTheme.titleMedium?.copyWith(color: AppColors.ink)),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(message!, style: const TextStyle(color: AppColors.ink)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
