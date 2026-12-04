import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/router/route_paths.dart';
import '../widgets/empty_state.dart';

/// Bilinmeyen yol.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Sayfa bulunamadı',
        message: 'Aradığın sayfa yok ya da taşınmış.',
        action: FilledButton(
          onPressed: () => context.go(RoutePaths.home),
          child: const Text('Ana sayfaya dön'),
        ),
      ),
    );
  }
}
