import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Bölüm başlığı: isteğe bağlı ikon + kalın başlık + sağda aksiyon.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.icon, this.action});

  final String title;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm + 4),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 22),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
          ?action,
        ],
      ),
    );
  }
}
