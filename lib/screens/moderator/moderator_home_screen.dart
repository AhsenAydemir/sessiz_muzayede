import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Geçici moderatör paneli. Aşama 10'da doldurulur.
class ModeratorHomeScreen extends StatelessWidget {
  const ModeratorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moderatör paneli')),
      body: const EmptyState(
        icon: Icons.shield_outlined,
        title: 'Şikâyet ve uyuşmazlıklar',
        message: 'Bu panel Aşama 10\'da eklenecek.',
      ),
    );
  }
}
