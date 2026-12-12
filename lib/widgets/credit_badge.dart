import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/router/route_paths.dart';
import '../core/theme/app_theme.dart';
import '../providers/wallet_provider.dart';
import 'neo_box.dart';

/// AppBar'daki harcanabilir kredi rozeti (sarı, çerçeveli).
class CreditBadge extends StatelessWidget {
  const CreditBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final balance = context.watch<WalletProvider>().wallet?.balance;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.md),
      child: Tooltip(
        message: 'Cüzdanı aç (1 kredi = 1 saat)',
        child: NeoBox(
          onTap: () => context.push(RoutePaths.wallet),
          color: AppColors.yellow,
          radius: AppRadius.sm,
          shadow: 3,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.toll_rounded, size: 18, color: AppColors.ink),
              const SizedBox(width: 6),
              Text(
                balance == null ? '–' : '$balance kredi',
                style: const TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
