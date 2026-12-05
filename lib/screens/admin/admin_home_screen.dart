import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';

/// Admin paneli menüsü. Diğer bölümler Aşama 10'da açılır.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin paneli')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Katalog yönetimi'),
                  subtitle: const Text('Kategoriler ve beceriler'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(RoutePaths.adminCatalog),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const _SoonTile(
                icon: Icons.people_outline,
                title: 'Kullanıcılar',
                subtitle: 'Rol değiştirme ve askıya alma',
              ),
              const SizedBox(height: AppSpacing.sm),
              const _SoonTile(
                icon: Icons.insights_outlined,
                title: 'İstatistikler',
                subtitle: 'Kullanıcı, ilan, anlaşma ve kredi raporları',
              ),
              const SizedBox(height: AppSpacing.sm),
              const _SoonTile(
                icon: Icons.history,
                title: 'İşlem kayıtları',
                subtitle: 'Admin ve moderatör işlemlerinin geçmişi',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoonTile extends StatelessWidget {
  const _SoonTile({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        enabled: false,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text('$subtitle · Aşama 10'),
      ),
    );
  }
}
