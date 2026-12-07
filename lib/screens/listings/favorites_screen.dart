import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// Favorilerim: takip edilen ilanlar. Kaydırarak ya da kalbe basarak çıkarılır.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoriteProvider>();
    Widget body;
    if (provider.errorMessage != null) {
      body = ErrorView(message: provider.errorMessage!);
    } else if (provider.isLoading) {
      body = const LoadingView();
    } else if (provider.favorites.isEmpty) {
      body = const EmptyState(
        icon: Icons.favorite_border,
        title: 'Favorin yok',
        message: 'İlanlardaki kalbe dokunarak takip etmek istediklerini buraya ekle.',
      );
    } else {
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            itemCount: provider.favorites.length,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final f = provider.favorites[index];
              return Card(
                child: ListTile(
                  title: Text(f.listingTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${formatDate(f.createdAt)} tarihinde eklendi'),
                  onTap: () => context.push(RoutePaths.listingDetailPath(f.listingId)),
                  trailing: IconButton(
                    tooltip: 'Favorilerden çıkar',
                    icon: const Icon(Icons.favorite),
                    onPressed: () async {
                      final error = await provider.remove(f.listingId);
                      if (!context.mounted) return;
                      showAppSnackBar(
                        context,
                        error ?? 'Favorilerden çıkarıldı.',
                        isError: error != null,
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
    }
    return Scaffold(appBar: AppBar(title: const Text('Favorilerim')), body: body);
  }
}
