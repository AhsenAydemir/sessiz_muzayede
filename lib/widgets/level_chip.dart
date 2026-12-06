import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_skill.dart';

/// Beceri seviyesi rozeti: Uzman limon, Orta mavi, Başlangıç beyaz.
class LevelChip extends StatelessWidget {
  const LevelChip({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final bg = switch (level) {
      3 => AppColors.lime,
      2 => AppColors.blue,
      _ => Colors.white,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      child: Text(
        UserSkill.levelLabels[level] ?? 'Başlangıç',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
    );
  }
}
