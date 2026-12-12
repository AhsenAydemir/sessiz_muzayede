import 'package:flutter/material.dart';

import '../core/constants/app_enums.dart';
import '../core/theme/app_theme.dart';
import '../models/agreement.dart';
import 'neo_box.dart';
import 'service_card.dart';
import 'status_chip.dart';
import 'user_avatar.dart';

/// Anlaşma listesindeki kart.
class AgreementCard extends StatelessWidget {
  const AgreementCard({
    super.key,
    required this.agreement,
    required this.viewerUid,
    required this.onTap,
  });

  final Agreement agreement;
  final String viewerUid;
  final VoidCallback onTap;

  /// Kullanıcıya şu an ne yapması gerektiğini söyleyen kısa satır.
  String _hint() {
    final a = agreement;
    switch (a.status) {
      case AgreementStatus.active:
        if (a.meetingType == null) return 'Görüşmeyi planlayın';
        if (a.isReady(viewerUid)) return 'Karşı tarafın hazır olması bekleniyor';
        return 'Hazır olduğunda "Hazırım" de';
      case AgreementStatus.inSession:
        return 'Görüşme sürüyor';
      case AgreementStatus.delivered:
        return 'Görüşme bitti, onay bekleniyor';
      case AgreementStatus.completed:
        return 'Kredi aktarıldı';
      case AgreementStatus.cancelled:
        return 'İptal edildi, kredi iade edildi';
      case AgreementStatus.disputed:
        return 'Uyuşmazlık inceleniyor';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = agreement;
    final payer = a.isRequester(viewerUid);
    return NeoBox(
      onTap: onTap,
      color: a.status == AgreementStatus.inSession ? AppColors.lime : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  payer ? 'Hizmet alıyorsun' : 'Hizmet veriyorsun',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: a.status == AgreementStatus.inSession ? AppColors.ink : null,
                  ),
                ),
              ),
              AgreementStatusChip(status: a.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            a.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: a.status == AgreementStatus.inSession ? AppColors.ink : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              UserAvatar(name: a.otherName(viewerUid), radius: 14),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  a.otherName(viewerUid),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: a.status == AgreementStatus.inSession ? AppColors.ink : null,
                  ),
                ),
              ),
              CreditPill(credits: a.credits),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _hint(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: a.status == AgreementStatus.inSession
                  ? AppColors.ink
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
