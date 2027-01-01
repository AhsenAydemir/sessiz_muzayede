import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/user_avatar.dart';

/// Birebir sohbet: canlı mesajlar, gün ayraçları, okundu tikleri; mesaja
/// basılı tutunca Kopyala / Düzenle (15 dk) / Sil (15. tur).
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  late final Stream<Conversation?> _conversation;
  late final Stream<List<ChatMessage>> _messages;
  late final String _uid;
  // Düzenlenen mesaj (null: yeni mesaj yazılıyor)
  ChatMessage? _editing;
  bool _editingIsLatest = false;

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
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit(Conversation c) async {
    if (_editing != null) return _saveEdit(c);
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

  void _startEdit(ChatMessage message, bool isLatest) {
    setState(() {
      _editing = message;
      _editingIsLatest = isLatest;
      _input.text = message.text;
    });
    _focus.requestFocus();
  }

  void _cancelEdit() {
    setState(() => _editing = null);
    _input.clear();
  }

  Future<void> _saveEdit(Conversation c) async {
    final message = _editing!;
    if (!message.canEdit) {
      showAppSnackBar(context,
          'Mesaj sadece gönderildikten sonraki 15 dakika içinde düzenlenebilir.',
          isError: true);
      return;
    }
    final text = _input.text;
    if (text.trim().isEmpty) return;
    final provider = context.read<ChatProvider>();
    final ok = await provider.editMessage(c.id, message, text,
        isLatest: _editingIsLatest);
    if (!mounted) return;
    if (ok || text.trim() == message.text) {
      _cancelEdit();
    } else {
      showAppSnackBar(context, provider.errorMessage ?? 'Mesaj düzenlenemedi.',
          isError: true);
    }
  }

  Future<void> _delete(Conversation c, ChatMessage message, bool isLatest) async {
    final provider = context.read<ChatProvider>();
    final confirmed = await showConfirmDialog(
      context,
      title: 'Mesaj silinsin mi?',
      message: 'Mesaj iki taraftan da kalkar.',
      confirmLabel: 'Sil',
      destructive: true,
    );
    if (!confirmed) return;
    final ok = await provider.deleteMessage(c.id, message, isLatest: isLatest);
    if (!ok && mounted) {
      showAppSnackBar(context, provider.errorMessage ?? 'Mesaj silinemedi.',
          isError: true);
    }
  }

  /// Mesaja basılı tutunca açılan menü.
  Future<void> _showActions(Conversation c, ChatMessage message, bool isLatest) async {
    if (message.deleted) return;
    final isMine = message.senderId == _uid;
    final action = await showModalBottomSheet<_MessageAction>(
      context: context,
      showDragHandle: true,
      builder: (_) => _MessageActionsSheet(
        canEdit: isMine && message.canEdit,
        canDelete: isMine,
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MessageAction.copy:
        await Clipboard.setData(ClipboardData(text: message.text));
        if (mounted) showAppSnackBar(context, 'Mesaj kopyalandı.');
      case _MessageAction.edit:
        _startEdit(message, isLatest);
      case _MessageAction.delete:
        await _delete(c, message, isLatest);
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
        // Karşı taraf sohbeti son mesajımdan sonra açtıysa mesajlarım okundu
        final otherRead = !c.isUnreadFor(c.otherId(_uid));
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
              Expanded(
                child: _MessageList(
                  stream: _messages,
                  uid: _uid,
                  otherRead: otherRead,
                  onLongPress: (m, isLatest) => _showActions(c, m, isLatest),
                ),
              ),
              if (_editing != null)
                _EditingBar(original: _editing!.text, onCancel: _cancelEdit),
              _Composer(
                controller: _input,
                focusNode: _focus,
                editing: _editing != null,
                sending: context.watch<ChatProvider>().isSending,
                onSend: () => _submit(c),
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _MessageAction { copy, edit, delete }

/// Mesaja basılı tutunca: Kopyala, (kendi mesajımsa) Düzenle ve Sil.
class _MessageActionsSheet extends StatelessWidget {
  const _MessageActionsSheet({required this.canEdit, required this.canDelete});

  final bool canEdit;
  final bool canDelete;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    void pick(_MessageAction a) => Navigator.of(context).pop(a);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text('Kopyala'),
            onTap: () => pick(_MessageAction.copy),
          ),
          if (canEdit)
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Düzenle'),
              onTap: () => pick(_MessageAction.edit),
            ),
          if (canDelete)
            ListTile(
              leading: Icon(Icons.delete_outline, color: error),
              title: Text('Sil', style: TextStyle(color: error)),
              onTap: () => pick(_MessageAction.delete),
            ),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({
    required this.stream,
    required this.uid,
    required this.otherRead,
    required this.onLongPress,
  });

  final Stream<List<ChatMessage>> stream;
  final String uid;
  final bool otherRead;
  final void Function(ChatMessage message, bool isLatest) onLongPress;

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
        // reverse: en yeni mesaj (index 0) altta, klavye açılınca görünür kalır
        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final m = messages[index];
            final day = m.createdAt ?? DateTime.now();
            // Bir önceki (daha eski) mesaj başka gündeyse üstüne gün ayracı
            final older = index + 1 < messages.length ? messages[index + 1] : null;
            final showHeader = older == null ||
                !isSameDay(day, older.createdAt ?? DateTime.now());
            return Column(
              children: [
                if (showHeader) _DayHeader(date: day),
                _Bubble(
                  message: m,
                  isMine: m.senderId == uid,
                  read: otherRead,
                  onLongPress: () => onLongPress(m, index == 0),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(formatDayHeader(date), style: theme.textTheme.labelMedium),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.isMine,
    required this.read,
    required this.onLongPress,
  });

  final ChatMessage message;
  final bool isMine;
  final bool read;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = isMine ? AppColors.lime : theme.colorScheme.surface;
    final fg = isMine ? AppColors.ink : theme.colorScheme.onSurface;
    final meta = isMine ? AppColors.ink : theme.colorScheme.onSurfaceVariant;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        child: GestureDetector(
          onLongPress: message.deleted ? null : onLongPress,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: message.deleted ? theme.colorScheme.surface : bg,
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
                if (message.deleted)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.block, size: 16, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        ChatMessage.deletedText,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  )
                else
                  Text(message.text, style: TextStyle(color: fg)),
                const SizedBox(height: 2),
                _MetaRow(
                  message: message,
                  isMine: isMine,
                  read: read,
                  color: message.deleted ? theme.colorScheme.onSurfaceVariant : meta,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Balonun altı: "düzenlendi", saat ve (benim mesajımsa) tik.
class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.message,
    required this.isMine,
    required this.read,
    required this.color,
  });

  final ChatMessage message;
  final bool isMine;
  final bool read;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(color: color);
    final pending = message.createdAt == null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.isEdited && !message.deleted) Text('düzenlendi  ', style: style),
        Text(pending ? '' : formatClock(message.createdAt), style: style),
        if (isMine && !message.deleted) ...[
          const SizedBox(width: 4),
          Icon(
            pending ? Icons.schedule : (read ? Icons.done_all : Icons.done),
            size: 16,
            // Okundu: mavi çift tik (WhatsApp'taki gibi)
            color: read && !pending ? const Color(0xFF1565C0) : color,
            semanticLabel: pending ? 'Gönderiliyor' : (read ? 'Okundu' : 'Gönderildi'),
          ),
        ],
      ],
    );
  }
}

/// Düzenleme sırasında yazma kutusunun üstündeki şerit.
class _EditingBar extends StatelessWidget {
  const _EditingBar({required this.original, required this.onCancel});

  final String original;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
      child: Row(
        children: [
          const Icon(Icons.edit_outlined, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mesajı düzenle', style: theme.textTheme.labelLarge),
                Text(original, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Vazgeç',
            icon: const Icon(Icons.close),
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.editing,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool editing;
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
                focusNode: focusNode,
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
              tooltip: editing ? 'Kaydet' : 'Gönder',
              onPressed: sending ? null : onSend,
              icon: Icon(editing ? Icons.check_rounded : Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
