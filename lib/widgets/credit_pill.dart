import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Sarı kredi rozeti: "3 kredi" ya da ilanlarda "En az 3 kredi".
class CreditPill extends StatelessWidget {
  const CreditPill({super.key, required this.credits, this.prefix});

  final int credits;
  final String? prefix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.toll_rounded, size: 16, color: AppColors.ink),
          const SizedBox(width: 4),
          Text(
            prefix == null ? '$credits kredi' : '$prefix $credits kredi',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
