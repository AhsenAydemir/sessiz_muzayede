import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/neo_box.dart';

/// Alt gezinme çubuklu ana iskelet: Keşfet, Anlaşmalar, (+ İlan ver),
/// Mesajlar, Profil. Ortadaki + bir sekme değil, ilan formunu açar.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  // go_router her sekmenin kendi geçmişini ayrı tutar
  final StatefulNavigationShell navigationShell;

  // Ortadaki + butonunun gezinme çubuğundaki sırası
  static const int _plusIndex = 2;

  // Sekme sırası (0..3) → çubuktaki sıra (0..4)
  int get _selectedIndex {
    final branch = navigationShell.currentIndex;
    return branch < _plusIndex ? branch : branch + 1;
  }

  void _onTap(BuildContext context, int index) {
    if (index == _plusIndex) {
      context.push(RoutePaths.listingNew);
      return;
    }
    final branch = index < _plusIndex ? index : index - 1;
    navigationShell.goBranch(
      branch,
      // Aynı sekmeye tekrar basınca sekmenin başına dön
      initialLocation: branch == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => _onTap(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Keşfet',
          ),
          NavigationDestination(
            icon: Icon(Icons.handshake_outlined),
            selectedIcon: Icon(Icons.handshake),
            // Kısa etiket: dar ekranda tek satır kalsın
            label: 'Anlaşma',
          ),
          NavigationDestination(
            icon: _PlusIcon(),
            label: 'İlan ver',
            tooltip: 'Yeni ilan ver',
          ),
          NavigationDestination(
            icon: _ChatIcon(selected: false),
            selectedIcon: _ChatIcon(selected: true),
            label: 'Mesajlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

/// Pembe, kalın çerçeveli + kutusu.
class _PlusIcon extends StatelessWidget {
  const _PlusIcon();

  @override
  Widget build(BuildContext context) {
    return const NeoBox(
      color: AppColors.pink,
      radius: AppRadius.sm,
      shadow: 2,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Icon(Icons.add, color: AppColors.ink, size: 24),
    );
  }
}

/// Mesajlar ikonu; okunmamış sohbet sayısı rozette.
class _ChatIcon extends StatelessWidget {
  const _ChatIcon({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final count = context.watch<ChatProvider>().unreadCount;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: Icon(selected ? Icons.chat_bubble : Icons.chat_bubble_outline),
    );
  }
}
