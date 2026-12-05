import 'package:flutter/material.dart';

/// Adın baş harflerinden renkli avatar (fotoğraf yok).
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.radius = 20});

  final String name;
  final double radius;

  static const List<Color> _palette = [
    Color(0xFF2F4858),
    Color(0xFF33658A),
    Color(0xFF55828B),
    Color(0xFFF6AE2D),
    Color(0xFFF26419),
    Color(0xFF7A6C5D),
    Color(0xFF9C6644),
    Color(0xFF6D597A),
  ];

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
    // Aynı isim her zaman aynı renk
    final index = name.codeUnits.fold<int>(0, (a, b) => a + b) % _palette.length;
    final background = _palette[index];
    final foreground =
        ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? Colors.white
            : Colors.black87;
    return CircleAvatar(
      radius: radius,
      backgroundColor: background,
      child: Text(
        initialsOf(name),
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.75,
        ),
      ),
    );
  }
}
