import 'package:flutter/material.dart';

import '../../widgets/empty_state.dart';

/// Geçici admin paneli. Aşama 3 (katalog) ve 10'da doldurulur.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin paneli')),
      body: const EmptyState(
        icon: Icons.admin_panel_settings_outlined,
        title: 'Yönetim',
        message: 'Kullanıcı, katalog ve log yönetimi sonraki aşamalarda.',
      ),
    );
  }
}
