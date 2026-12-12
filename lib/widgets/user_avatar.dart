import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../providers/avatar_provider.dart';

/// Çerçeveli yuvarlak avatar. uid verilirse ve kullanıcının profil
/// fotoğrafı varsa fotoğraf; yoksa adın baş harfleri renkli zeminde.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.uid, this.radius = 20});

  final String name;
  final String? uid;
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
    final photo = uid == null ? null : context.watch<AvatarProvider>().photoOf(uid!);
    // Aynı isim her zaman aynı vurgu rengi
    final index = name.codeUnits.fold<int>(0, (a, b) => a + b);
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.accentAt(index),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: radius > 30 ? 2.5 : 2),
        image: photo == null
            ? null
            : DecorationImage(image: MemoryImage(photo), fit: BoxFit.cover),
      ),
      child: photo != null
          ? null
          : Text(
              initialsOf(name),
              semanticsLabel: name,
              style: TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.72,
              ),
            ),
    );
  }
}
