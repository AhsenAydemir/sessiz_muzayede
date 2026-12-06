import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Adın baş harflerinden çerçeveli renkli avatar (fotoğraf yok).
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.radius = 20});

  final String name;
  final double radius;

  // "Ahsen Aydemir" → "AA", "ahsen" → "A"
  static String initialsOf(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // Aynı isim her zaman aynı vurgu rengi
    final index = name.codeUnits.fold<int>(0, (a, b) => a + b);
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.accentAt(index),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: radius > 30 ? 2.5 : 2),
      ),
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.72,
        ),
      ),
    );
  }
}
