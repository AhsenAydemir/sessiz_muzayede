import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../providers/chat_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/credit_badge.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/notification_bell.dart';
import '../../widgets/user_avatar.dart';

/// Mesajlar sekmesi: sohbetler, okunmamışlar kalın ve noktalı.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatProvider>();
    final uid = context.watch<SessionProvider>().uid ?? '';
    Widget body;
    if (provider.errorMessage != null && provider.conversations.isEmpty) {
      body = ErrorView(message: provider.errorMessage!);
    } else if (provider.isLoading) {
      body = const LoadingView();
    } else {
      // Henüz mesaj yazılmamış boş sohbetler listelenmez
      final list =
          provider.conversations.where((c) => c.lastMessage.isNotEmpty).toList();
      if (list.isEmpty) {
        body = const EmptyState(
          icon: Icons.chat_bubble_outline,
          title: 'Henüz mesajın yok',
          message: 'Bir profilde ya da anlaşmada "Mesaj" butonuyla sohbet başlat.',
        );
      } else {
        body = Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: list.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final c = list[index];
                final unread = c.isUnreadFor(uid);
                final mine = c.lastSenderId == uid;
                return ListTile(
                  leading: UserAvatar(name: c.otherName(uid), uid: c.otherId(uid)),
                  title: Text(
                    c.otherName(uid),
                    style: TextStyle(
                        fontWeight: unread ? FontWeight.w800 : FontWeight.w600),
                  ),
                  subtitle: Text(
                    mine ? 'Sen: ${c.lastMessage}' : c.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: unread ? FontWeight.w700 : null),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(formatShortTime(c.updatedAt),
                          style: Theme.of(context).textTheme.bodySmall),
                      if (unread) ...[
                        const SizedBox(height: 4),
                        const Icon(Icons.circle, size: 10, semanticLabel: 'Okunmadı'),
                      ],
                    ],
                  ),
                  onTap: () => context.push(RoutePaths.chatPath(c.id)),
                );
              },
            ),
          ),
        );
      }
    }
    return Scaffold(
      body: NestedScrollView(
        // Üst çubuk sayfayla birlikte kayar (ana sekmelerde ortak davranış)
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
        title: const Text('Mesajlar'),
        actions: const [CreditBadge(), NotificationBell(), SizedBox(width: AppSpacing.xs)],
          ),
        ],
        body: body,
      ),
    );
  }
}
