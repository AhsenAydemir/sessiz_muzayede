import 'package:flutter/material.dart';

import '../core/constants/app_enums.dart';
import '../core/theme/app_theme.dart';

/// İlan durumu rozeti: Açık limon, Anlaşmada mavi, Tamamlandı nane,
/// İptal / Süresi doldu beyaz.
class ListingStatusChip extends StatelessWidget {
  const ListingStatusChip({super.key, required this.status, this.isPastDeadline = false});

  final ListingStatus status;
  // Durum "açık" ama bitiş geçmişse "Süresi doldu" göster
  final bool isPastDeadline;

  @override
  Widget build(BuildContext context) {
    final shown = isPastDeadline ? ListingStatus.expired : status;
    final bg = switch (shown) {
      ListingStatus.open => AppColors.lime,
      ListingStatus.inAgreement => AppColors.blue,
      ListingStatus.completed => AppColors.mint,
      _ => Colors.white,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Text(
        shown.label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// Teklif durumu rozeti: Bekliyor sarı, Karşı teklif turuncu,
/// Kabul edildi nane, Reddedildi / Geri çekildi beyaz.
class BidStatusChip extends StatelessWidget {
  const BidStatusChip({super.key, required this.status});

  final BidStatus status;

  @override
  Widget build(BuildContext context) {
    final bg = switch (status) {
      BidStatus.pending => AppColors.yellow,
      BidStatus.countered => AppColors.orange,
      BidStatus.accepted => AppColors.mint,
      _ => Colors.white,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// Anlaşma durumu rozeti.
class AgreementStatusChip extends StatelessWidget {
  const AgreementStatusChip({super.key, required this.status});

  final AgreementStatus status;

  @override
  Widget build(BuildContext context) {
    final bg = switch (status) {
      AgreementStatus.active => AppColors.yellow,
      AgreementStatus.inSession => AppColors.lime,
      AgreementStatus.delivered => AppColors.blue,
      AgreementStatus.completed => AppColors.mint,
      AgreementStatus.disputed => AppColors.orange,
      AgreementStatus.cancelled => Colors.white,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
