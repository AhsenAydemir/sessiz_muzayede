import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/app_notification.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

/// Bildirimler: dokun → okundu + ilgili ekran; sağa ya da sola kaydır → sil.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static IconData _iconFor(String type) {
    switch (type) {
      case NotificationTypes.bidNew:
      case NotificationTypes.directRequest:
        return Icons.gavel_rounded;
      case NotificationTypes.bidCountered:
        return Icons.swap_horiz;
      case NotificationTypes.bidAccepted:
        return Icons.handshake_outlined;
      case NotificationTypes.bidRejected:
      case NotificationTypes.agreementCancelled:
        return Icons.block;
      case NotificationTypes.meetingPlanned:
        return Icons.event_available_outlined;
      case NotificationTypes.messageNew:
        return Icons.chat_bubble_outline;
      default:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    Widget body;
    if (provider.errorMessage != null) {
      body = ErrorView(message: provider.errorMessage!);
    } else if (provider.isLoading) {
      body = const LoadingView();
    } else if (provider.items.isEmpty) {
      body = const EmptyState(
        icon: Icons.notifications_none,
        title: 'Bildirimin yok',
        message: 'Teklif, anlaşma ve görüşme haberleri burada görünür.',
      );
    } else {
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            itemCount: provider.items.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final n = provider.items[index];
              return Dismissible(
                key: ValueKey(n.id),
                // İki yöne de kaydırınca silinir
                direction: DismissDirection.horizontal,
                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: AppSpacing.lg),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: const Icon(Icons.delete_outline),
                ),
                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: AppSpacing.lg),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: const Icon(Icons.delete_outline),
                ),
                onDismissed: (_) async {
                  final error = await provider.delete(n);
                  if (error != null && context.mounted) {
                    showAppSnackBar(context, error, isError: true);
                  }
                },
                child: _Tile(notification: n, icon: _iconFor(n.type)),
              );
            },
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          if (provider.unreadCount > 0)
            TextButton(
              onPressed: () async {
                final error = await provider.markAllRead();
                if (error != null && context.mounted) {
                  showAppSnackBar(context, error, isError: true);
                }
              },
              child: const Text('Tümünü okundu yap'),
            ),
        ],
      ),
      body: body,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.notification, required this.icon});

  final AppNotification notification;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = notification;
    return ListTile(
      tileColor: n.isRead ? null : theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      leading: Icon(icon),
      title: Text(
        n.title,
        style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w800),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(n.body),
          const SizedBox(height: 2),
          Text(formatDateTime(n.createdAt), style: theme.textTheme.bodySmall),
        ],
      ),
      isThreeLine: true,
      trailing: n.isRead
          ? null
          : const Icon(Icons.circle, size: 10, semanticLabel: 'Okunmadı'),
      onTap: () {
        context.read<NotificationProvider>().markRead(n);
        context.push(n.route);
      },
    );
  }
}
