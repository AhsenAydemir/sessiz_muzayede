import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tasarımın imzası: kalın mürekkep çerçeve + bulanıksız ofset gölge.
/// Vurgulu bloklar (ilan/hizmet kartı, cüzdan, arama, rozet) bununla çizilir.
class NeoBox extends StatelessWidget {
  const NeoBox({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.radius = AppRadius.lg,
    this.shadow = 4,
    this.borderWidth = 2,
    this.onTap,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  // 0 → gölgesiz
  final double shadow;
  final double borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = scheme.onSurface;
    final shape = BorderRadius.circular(radius);
    return Container(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: shadow > 0 ? AppShadows.hard(ink, offset: shadow) : null,
      ),
      child: Material(
        color: color ?? scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: shape,
          side: BorderSide(color: ink, width: borderWidth),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
