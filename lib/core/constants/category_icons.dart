import 'package:flutter/material.dart';

/// Kategori ikon anahtarı → Material ikon. Firestore'da anahtar saklanır.
/// Yeni anahtar eklenirse firestore.rules validCategory listesine de eklenir.
class CategoryIcons {
  CategoryIcons._();

  static const Map<String, IconData> icons = {
    'math': Icons.calculate_outlined,
    'physics': Icons.electric_bolt_outlined,
    'chemistry': Icons.science_outlined,
    'biology': Icons.biotech_outlined,
    'literature': Icons.menu_book_outlined,
    'social': Icons.public,
    'translate': Icons.translate,
    'exam': Icons.assignment_outlined,
    'code': Icons.code,
    'data': Icons.insights_outlined,
    'it': Icons.computer_outlined,
    'office': Icons.table_chart_outlined,
    'palette': Icons.palette_outlined,
    'camera': Icons.photo_camera_outlined,
    'music': Icons.music_note_outlined,
    'art': Icons.brush_outlined,
    'career': Icons.work_outline,
    'marketing': Icons.campaign_outlined,
    'finance': Icons.account_balance_outlined,
    'growth': Icons.self_improvement,
    'fitness': Icons.fitness_center,
    'food': Icons.restaurant_outlined,
    'home_repair': Icons.home_repair_service_outlined,
    'car': Icons.directions_car_outlined,
    'paperwork': Icons.description_outlined,
    'care': Icons.volunteer_activism_outlined,
    'school': Icons.school_outlined,
    'other': Icons.category_outlined,
  };

  static const Map<String, String> labels = {
    'math': 'Matematik',
    'physics': 'Fizik',
    'chemistry': 'Kimya',
    'biology': 'Biyoloji',
    'literature': 'Edebiyat',
    'social': 'Sosyal bilimler',
    'translate': 'Dil',
    'exam': 'Sınav',
    'code': 'Yazılım',
    'data': 'Veri',
    'it': 'Bilgisayar',
    'office': 'Ofis',
    'palette': 'Tasarım',
    'camera': 'Fotoğraf ve video',
    'music': 'Müzik',
    'art': 'Sanat',
    'career': 'Kariyer',
    'marketing': 'Pazarlama',
    'finance': 'Finans',
    'growth': 'Kişisel gelişim',
    'fitness': 'Spor',
    'food': 'Yemek',
    'home_repair': 'Ev ve tamir',
    'car': 'Araç',
    'paperwork': 'Resmi işler',
    'care': 'Bakım ve destek',
    'school': 'Eğitim',
    'other': 'Diğer',
  };

  static IconData of(String key) => icons[key] ?? Icons.category_outlined;
}
