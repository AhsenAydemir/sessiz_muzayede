import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/session_provider.dart';

/// Geçici ana ekran: oturum ve rol bilgisini gösterir. Aşama 2'de HomeShell olur.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: 'Çıkış yap',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<SessionProvider>().signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(session.email ?? '-'),
              subtitle: Text('Rol: ${session.role.label}'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (session.isStaff)
            OutlinedButton.icon(
              onPressed: () => context.push(RoutePaths.moderator),
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Moderatör paneli'),
            ),
          if (session.isAdmin) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => context.push(RoutePaths.admin),
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: const Text('Admin paneli'),
            ),
          ],
        ],
      ),
    );
  }
}
