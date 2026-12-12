import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';

/// Admin paneli menüsü.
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
            children: const [
              _Tile(
                icon: Icons.insights_outlined,
                title: 'İstatistikler',
                subtitle: 'Kullanıcı, ilan, anlaşma ve kredi sayıları',
                route: RoutePaths.adminStats,
              ),
              _Tile(
                icon: Icons.people_outline,
                title: 'Kullanıcılar',
                subtitle: 'Rol değiştirme ve askıya alma',
                route: RoutePaths.adminUsers,
              ),
              _Tile(
                icon: Icons.gavel_rounded,
                title: 'Şikâyetler ve uyuşmazlıklar',
                subtitle: 'Moderatör paneli; kredi kararları burada verilir',
                route: RoutePaths.moderator,
              ),
              _Tile(
                icon: Icons.category_outlined,
                title: 'Katalog yönetimi',
                subtitle: 'Kategoriler ve beceriler',
                route: RoutePaths.adminCatalog,
              ),
              _Tile(
                icon: Icons.history,
                title: 'İşlem kayıtları',
                subtitle: 'Admin ve moderatör işlemlerinin geçmişi',
                route: RoutePaths.adminLogs,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(route),
        ),
      ),
    );
  }
}
