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
    final onLime = a.status == AgreementStatus.inSession ? AppColors.ink : null;
    return NeoBox(
      onTap: onTap,
      color: a.status == AgreementStatus.inSession ? AppColors.lime : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Karşı taraf solda: fotoğraf + ad + rol; sağda durum
          Row(
            children: [
              UserAvatar(
                name: a.otherName(viewerUid),
                uid: a.otherId(viewerUid),
                radius: 18,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.otherName(viewerUid),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700, color: onLime),
                    ),
                    Text(
                      payer ? 'Hizmet alıyorsun' : 'Hizmet veriyorsun',
                      style: theme.textTheme.bodySmall?.copyWith(color: onLime),
                    ),
                  ],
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
            style: theme.textTheme.titleLarge?.copyWith(color: onLime),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  _hint(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: onLime ?? theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              CreditPill(credits: a.credits),
            ],
          ),
        ],
      ),
    );
  }
}
