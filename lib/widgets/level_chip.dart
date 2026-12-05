import 'package:flutter/material.dart';

import '../models/user_skill.dart';

/// Beceri seviyesi rozeti: Başlangıç / Orta / Uzman.
class LevelChip extends StatelessWidget {
  const LevelChip({super.key, required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color bg, Color fg) = switch (level) {
      3 => (scheme.primary, scheme.onPrimary),
      2 => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        UserSkill.levelLabels[level] ?? 'Başlangıç',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
