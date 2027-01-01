import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import '../services/chat_service.dart';

/// Sohbet listesi (canlı) + mesaj gönderme. Okunmamış sohbet sayısı alt
/// menüdeki Mesajlar rozetinde gösterilir.
class ChatProvider extends ChangeNotifier {
  ChatProvider(this._service);

  final ChatService _service;
  StreamSubscription<List<Conversation>>? _sub;
  String? _uid;
  bool _disposed = false;

  List<Conversation> _conversations = const [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  int get unreadCount =>
      _uid == null ? 0 : _conversations.where((c) => c.isUnreadFor(_uid!)).length;

  /// ProxyProvider'dan çağrılır; build sırasında notify etmez.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _conversations = const [];
    _errorMessage = null;
    _isLoading = uid != null;
    if (uid == null) {
      scheduleMicrotask(_safeNotify);
      return;
    }
    _sub = _service.watchMyConversations(uid).listen((list) {
      _conversations = list;
      _isLoading = false;
      _safeNotify();
    }, onError: (Object error) {
      debugPrint('Sohbetler dinlenemedi: $error');
      _isLoading = false;
      _errorMessage = 'Sohbetler yüklenemedi.';
      _safeNotify();
    });
  }

  Stream<Conversation?> watchConversation(String id) => _service.watchConversation(id);
  Stream<List<ChatMessage>> watchMessages(String id) => _service.watchMessages(id);

  /// Sohbeti aç (yoksa oluştur). Hata olursa null; mesaj errorMessage'da.
  Future<String?> open({
    required String myUid,
    required String myName,
    required String otherUid,
    required String otherName,
  }) async {
    try {
      _errorMessage = null;
      return await _service.openConversation(
        myUid: myUid,
        myName: myName,
        otherUid: otherUid,
        otherName: otherName,
      );
    } on AppException catch (e) {
      _errorMessage = e.message;
      return null;
    }
  }

  Future<bool> send(Conversation c, String senderId, String text) async {
    if (text.trim().isEmpty) return false;
    _isSending = true;
    _errorMessage = null;
    _safeNotify();
    try {
      await _service.send(
        convId: c.id,
        senderId: senderId,
        otherUid: c.otherId(senderId),
        text: text,
      );
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isSending = false;
      _safeNotify();
    }
  }

  Future<bool> editMessage(String convId, ChatMessage message, String text,
      {required bool isLatest}) {
    if (text.trim().isEmpty || text.trim() == message.text) {
      return Future.value(false);
    }
    return _runAction(() => _service.editMessage(
        convId: convId, messageId: message.id, text: text, isLatest: isLatest));
  }

  Future<bool> deleteMessage(String convId, ChatMessage message,
      {required bool isLatest}) {
    return _runAction(() => _service.deleteMessage(
        convId: convId, messageId: message.id, isLatest: isLatest));
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    _errorMessage = null;
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    }
  }

  Future<void> markRead(String convId, String uid) => _service.markRead(convId, uid);

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
