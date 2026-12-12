import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format.dart';
import '../../models/chat_message.dart';
import '../../models/conversation.dart';
import '../../providers/chat_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/user_avatar.dart';

/// Birebir sohbet: canlı mesajlar, altta yazma kutusu.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  late final Stream<Conversation?> _conversation;
  late final Stream<List<ChatMessage>> _messages;
  late final String _uid;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ChatProvider>();
    _uid = context.read<SessionProvider>().uid ?? '';
    _conversation = provider.watchConversation(widget.conversationId);
    _messages = provider.watchMessages(widget.conversationId);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send(Conversation c) async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    final provider = context.read<ChatProvider>();
    _input.clear();
    final ok = await provider.send(c, _uid, text);
    if (!ok && mounted) {
      // Gönderilemeyen metni geri koy
      _input.text = text;
      showAppSnackBar(context, provider.errorMessage ?? 'Mesaj gönderilemedi.',
          isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Conversation?>(
      stream: _conversation,
      builder: (context, snapshot) {
        final c = snapshot.data;
        if (snapshot.hasError ||
            (snapshot.connectionState == ConnectionState.active && c == null)) {
          return Scaffold(
            appBar: AppBar(title: const Text('Sohbet')),
            body: const EmptyState(
              icon: Icons.chat_bubble_outline,
              title: 'Sohbet bulunamadı',
            ),
          );
        }
        if (c == null) {
          return const Scaffold(body: LoadingView());
        }
        // Açıkken gelen mesajlar da okundu sayılır
        if (c.isUnreadFor(_uid)) {
          final provider = context.read<ChatProvider>();
          WidgetsBinding.instance
              .addPostFrameCallback((_) => provider.markRead(c.id, _uid));
        }
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            // Karşı tarafın fotoğrafı + adı; dokununca profili
            title: InkWell(
              onTap: () => context.push(RoutePaths.publicProfilePath(c.otherId(_uid))),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  UserAvatar(name: c.otherName(_uid), uid: c.otherId(_uid), radius: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(c.otherName(_uid), overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(child: _MessageList(stream: _messages, uid: _uid)),
              _Composer(
                controller: _input,
                sending: context.watch<ChatProvider>().isSending,
                onSend: () => _send(c),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.stream, required this.uid});

  final Stream<List<ChatMessage>> stream;
  final String uid;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChatMessage>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const ErrorView(message: 'Mesajlar yüklenemedi.');
        }
        if (!snapshot.hasData) return const LoadingView();
        final messages = snapshot.data!;
        if (messages.isEmpty) {
          return const EmptyState(
            icon: Icons.waving_hand_outlined,
            title: 'İlk mesajı sen yaz',
            message: 'Görüşme için uygun gün ve saati konuşabilirsiniz.',
          );
        }
        // reverse: en yeni mesaj altta, klavye açılınca görünür kalır
        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final m = messages[index];
            return _Bubble(message: m, isMine: m.senderId == uid);
          },
        );
      },
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.isMine});

  final ChatMessage message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = isMine ? AppColors.lime : theme.colorScheme.surface;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: theme.colorScheme.onSurface, width: 1.5),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppRadius.md),
              topRight: const Radius.circular(AppRadius.md),
              bottomLeft: Radius.circular(isMine ? AppRadius.md : 4),
              bottomRight: Radius.circular(isMine ? 4 : AppRadius.md),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                message.text,
                style: TextStyle(
                  color: isMine ? AppColors.ink : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                message.createdAt == null
                    ? 'gönderiliyor'
                    : formatShortTime(message.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isMine ? AppColors.ink : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Mesaj yaz',
                  counterText: '',
                ),
                onSubmitted: (_) => onSend(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: 'Gönder',
              onPressed: sending ? null : onSend,
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
