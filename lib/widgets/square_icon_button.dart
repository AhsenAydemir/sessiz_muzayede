import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'neo_box.dart';

/// AppBar'daki çerçeveli kare ikon butonu (ayarlar, bildirim).
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Tooltip(
        message: tooltip,
        child: NeoBox(
          radius: AppRadius.sm,
          shadow: 3,
          padding: const EdgeInsets.all(10),
          onTap: onPressed,
          child: Icon(icon, size: 22),
        ),
      ),
    );
  }
}
