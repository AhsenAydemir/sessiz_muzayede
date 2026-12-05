import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../models/service_offer.dart';
import '../../providers/service_offer_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/service_card.dart';

/// Hizmetlerim: listele, aktif/pasif, düzenle, sil, yeni ekle.
class MyServicesScreen extends StatefulWidget {
  const MyServicesScreen({super.key});

  @override
  State<MyServicesScreen> createState() => _MyServicesScreenState();
}

class _MyServicesScreenState extends State<MyServicesScreen> {
  late final Stream<List<ServiceOffer>> _stream;

  @override
  void initState() {
    super.initState();
    final uid = context.read<SessionProvider>().uid ?? '';
    _stream = context.read<ServiceOfferProvider>().watchServicesOf(uid);
  }

  Future<void> _toggle(ServiceOffer service, bool value) async {
    final provider = context.read<ServiceOfferProvider>();
    final ok = await provider.setActive(service.id, value);
    if (!ok && mounted) {
      showAppSnackBar(context, provider.errorMessage ?? 'Güncellenemedi.',
          isError: true);
    }
  }

  Future<void> _delete(ServiceOffer service) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hizmeti sil',
      message: '"${service.title}" kalıcı olarak silinsin mi? '
          'Sadece gizlemek istersen anahtarı kapat.',
      confirmLabel: 'Sil',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final provider = context.read<ServiceOfferProvider>();
    final done = await provider.delete(service.id);
    if (!mounted) return;
    showAppSnackBar(
      context,
      done ? 'Hizmet silindi.' : (provider.errorMessage ?? 'Silinemedi.'),
      isError: !done,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hizmetlerim')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.serviceNew),
        icon: const Icon(Icons.add),
        label: const Text('Hizmet ekle'),
      ),
      body: StreamBuilder<List<ServiceOffer>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const ErrorView(message: 'Hizmetler yüklenemedi.');
          }
          if (!snapshot.hasData) return const LoadingView();
          final services = snapshot.data!;
          if (services.isEmpty) {
            return const EmptyState(
              icon: Icons.volunteer_activism_outlined,
              title: 'Henüz hizmet eklemedin',
              message: 'Sunduğun hizmetler profilinde görünür; başkaları '
                  'tek dokunuşla krediyle talep edebilir.',
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
                itemCount: services.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final service = services[index];
                  return ServiceCard(
                    service: service,
                    footer: Row(
                      children: [
                        Switch(
                          value: service.isActive,
                          onChanged: (v) => _toggle(service, v),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(service.isActive ? 'Aktif' : 'Pasif'),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Düzenle',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => context
                              .push(RoutePaths.serviceEditPath(service.id)),
                        ),
                        IconButton(
                          tooltip: 'Sil',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(service),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
