import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_enums.dart';
import '../core/router/route_paths.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_format.dart';
import '../models/bid.dart';
import '../providers/agreement_provider.dart';
import '../providers/bid_provider.dart';
import '../providers/wallet_provider.dart';
import 'app_snackbar.dart';
import 'confirm_dialog.dart';
import 'credit_offer_sheet.dart';
import 'neo_box.dart';
import 'service_card.dart';
import 'status_chip.dart';
import 'tag_chip.dart';
import 'user_avatar.dart';

/// Tek teklif kartı. Bakan kişiye göre doğru butonları gösterir:
/// teklifi alan → Reddet / Karşı teklif / Kabul et,
/// gönderen → Düzenle / Geri çek / Karşı teklifi kabul et.
class BidTile extends StatelessWidget {
  const BidTile({
    super.key,
    required this.bid,
    required this.viewerUid,
    this.showTitle = false,
    this.maxCredits,
  });

  final Bid bid;
  final String viewerUid;
  // Listelerde hangi ilan/hizmet olduğunu göstermek için
  final bool showTitle;
  // İlan teklifini düzenlerken üst sınır (bilinmiyorsa ilan detayına gidilir)
  final int? maxCredits;

  bool get _isCreator => bid.createdBy == viewerUid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final otherName = bid.otherName(viewerUid);
    final otherId = bid.otherId(viewerUid);
    return NeoBox(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle) ...[
            Row(
              children: [
                TagChip(
                  label: bid.type == BidType.listing ? 'İlan teklifi' : 'Doğrudan talep',
                  color: bid.type == BidType.listing ? AppColors.blue : AppColors.pink,
                ),
                const Spacer(),
                BidStatusChip(status: bid.status),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(bid.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
          ],
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: () => context.push(RoutePaths.publicProfilePath(otherId)),
                child: UserAvatar(name: otherName, uid: otherId, radius: 18),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(otherName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(
                      formatDateTime(bid.updatedAt ?? bid.createdAt),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              CreditPill(credits: bid.credits),
              if (!showTitle) ...[
                const SizedBox(width: AppSpacing.sm),
                BidStatusChip(status: bid.status),
              ],
            ],
          ),
          if (bid.message.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(bid.message, style: theme.textTheme.bodyMedium),
          ],
          if (bid.status == BidStatus.countered) ...[
            const SizedBox(height: AppSpacing.sm),
            _CounterBox(bid: bid, isCreator: _isCreator),
          ],
          ..._actions(context),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context) {
    final buttons = <Widget>[];
    if (_isCreator) {
      if (bid.status == BidStatus.pending) {
        buttons.add(TextButton(
          onPressed: () => _edit(context),
          child: const Text('Düzenle'),
        ));
      }
      if (bid.isActive) {
        buttons.add(TextButton(
          onPressed: () => _withdraw(context),
          child: const Text('Geri çek'),
        ));
      }
      if (bid.status == BidStatus.countered) {
        buttons.add(FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => _acceptCounter(context),
          child: const Text('Karşı teklifi kabul et'),
        ));
      }
    } else if (bid.status == BidStatus.pending) {
      buttons
        ..add(TextButton(
          onPressed: () => _reject(context),
          child: const Text('Reddet'),
        ))
        ..add(OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => _counter(context),
          child: const Text('Karşı teklif'),
        ))
        ..add(FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => _accept(context),
          child: const Text('Kabul et'),
        ));
    }
    if (bid.status == BidStatus.accepted) {
      // Anlaşma id'si = teklif id'si
      buttons.add(FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
        onPressed: () => context.push(RoutePaths.agreementDetailPath(bid.id)),
        icon: const Icon(Icons.handshake_outlined),
        label: const Text('Anlaşmaya git'),
      ));
    }
    if (buttons.isEmpty) return const [];
    return [
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        alignment: WrapAlignment.end,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: buttons,
      ),
    ];
  }

  Future<void> _report(BuildContext context, bool ok, String done) async {
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      ok ? done : (context.read<BidProvider>().errorMessage ?? 'İşlem yapılamadı.'),
      isError: !ok,
    );
  }

  /// Kabul: anlaşma oluşur, ödeyenin kredisi bloke edilir (tek transaction).
  Future<void> _accept(BuildContext context) async {
    final iPay = bid.requesterId == viewerUid;
    if (iPay) {
      final balance = context.read<WalletProvider>().wallet?.balance ?? 0;
      if (balance < bid.credits) {
        showAppSnackBar(
          context,
          'Kredin yetmiyor: ${bid.credits} kredi gerekli, kullanılabilir $balance.',
          isError: true,
        );
        return;
      }
    }
    final confirmed = await showConfirmDialog(
      context,
      title: 'Teklifi kabul et',
      message: iPay
          ? '${bid.credits} kredin bloke edilecek. Görüşme bitip ikiniz de '
              'onaylayınca ${bid.providerName} adlı kişiye aktarılır. '
              'Görüşme başlamadan iptal edersen iade edilir.'
          : '${bid.requesterName} adlı kişinin ${bid.credits} kredisi bloke '
              'edilecek. Görüşme bitip ikiniz de onaylayınca sana aktarılır.',
      confirmLabel: 'Kabul et',
    );
    if (!confirmed || !context.mounted) return;
    final provider = context.read<AgreementProvider>();
    final id = await provider.accept(bid, viewerUid);
    if (!context.mounted) return;
    if (id == null) {
      showAppSnackBar(context, provider.errorMessage ?? 'Kabul edilemedi.',
          isError: true);
      return;
    }
    showAppSnackBar(context, 'Anlaşma başladı.');
    context.push(RoutePaths.agreementDetailPath(id));
  }

  Future<void> _edit(BuildContext context) async {
    if (bid.type == BidType.listing && maxCredits == null) {
      context.push(RoutePaths.listingDetailPath(bid.listingId!));
      return;
    }
    final provider = context.read<BidProvider>();
    final ok = await showCreditOfferSheet(
      context,
      title: 'Teklifi düzenle',
      subtitle: bid.title,
      submitLabel: 'Güncelle',
      initialCredits: bid.credits,
      initialMessage: bid.message,
      maxCredits: maxCredits ?? 40,
      onSubmit: (credits, message) => provider.editBid(bid, credits, message),
    );
    if (ok && context.mounted) showAppSnackBar(context, 'Teklif güncellendi.');
  }

  Future<void> _withdraw(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Teklifi geri çek',
      message: 'Karşı taraf bu teklifi artık kabul edemez.',
      confirmLabel: 'Geri çek',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final ok = await context.read<BidProvider>().withdraw(bid);
    if (context.mounted) await _report(context, ok, 'Teklif geri çekildi.');
  }

  Future<void> _acceptCounter(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Karşı teklifi kabul et',
      message: 'Teklifin ${bid.counterCredits} kredi olarak güncellenir. '
          'Anlaşma, karşı taraf son onayı verince başlar.',
      confirmLabel: 'Kabul et',
    );
    if (!confirmed || !context.mounted) return;
    final ok = await context.read<BidProvider>().acceptCounter(bid);
    if (context.mounted) await _report(context, ok, 'Karşı teklif kabul edildi.');
  }

  Future<void> _reject(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Teklifi reddet',
      message: '${bid.otherName(viewerUid)} adlı kişinin teklifi reddedilsin mi? '
          'Bu işlem geri alınamaz.',
      confirmLabel: 'Reddet',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final ok = await context.read<BidProvider>().reject(bid);
    if (context.mounted) await _report(context, ok, 'Teklif reddedildi.');
  }

  Future<void> _counter(BuildContext context) async {
    final provider = context.read<BidProvider>();
    final ok = await showCreditOfferSheet(
      context,
      title: 'Karşı teklif ver',
      subtitle: '${bid.otherName(viewerUid)} ${bid.credits} kredi önerdi. '
          'Kendi tutarını yaz.',
      submitLabel: 'Karşı teklifi gönder',
      initialCredits: bid.credits,
      validator: (credits) => credits == bid.credits
          ? 'Karşı teklif, gelen tekliften farklı olmalı.'
          : null,
      onSubmit: (credits, message) => provider.counter(
        bid: bid,
        fromUid: viewerUid,
        credits: credits,
        message: message,
      ),
    );
    if (ok && context.mounted) showAppSnackBar(context, 'Karşı teklif gönderildi.');
  }
}

class _CounterBox extends StatelessWidget {
  const _CounterBox({required this.bid, required this.isCreator});

  final Bid bid;
  final bool isCreator;

  @override
  Widget build(BuildContext context) {
    final text = isCreator
        ? 'Karşı teklif: ${bid.counterCredits} kredi'
        : 'Karşı teklifin: ${bid.counterCredits} kredi. Yanıt bekleniyor.';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text,
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink)),
          if ((bid.counterMessage ?? '').isNotEmpty)
            Text(bid.counterMessage!, style: const TextStyle(color: AppColors.ink)),
        ],
      ),
    );
  }
}
