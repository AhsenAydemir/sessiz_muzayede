import 'package:flutter/material.dart';

/// Kategori ikon anahtarı → Material ikon. Firestore'da anahtar saklanır.
class CategoryIcons {
  CategoryIcons._();

  static const Map<String, IconData> icons = {
    'code': Icons.code,
    'school': Icons.school_outlined,
    'translate': Icons.translate,
    'palette': Icons.palette_outlined,
    'music': Icons.music_note_outlined,
    'home_repair': Icons.home_repair_service_outlined,
    'fitness': Icons.fitness_center,
    'other': Icons.category_outlined,
  };

  static const Map<String, String> labels = {
    'code': 'Yazılım',
    'school': 'Eğitim',
    'translate': 'Dil',
    'palette': 'Tasarım',
    'music': 'Müzik',
    'home_repair': 'Ev & Tamir',
    'fitness': 'Spor',
    'other': 'Diğer',
  };

  static IconData of(String key) => icons[key] ?? Icons.category_outlined;
}
