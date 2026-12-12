import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../models/app_notification.dart';
import '../services/notification_service.dart';

/// Giriş yapan kullanıcının bildirimleri (canlı) ve okunmamış sayısı.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._service);

  final NotificationService _service;
  StreamSubscription<List<AppNotification>>? _sub;
  String? _uid;
  bool _disposed = false;

  List<AppNotification> _items = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AppNotification> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get unreadCount => _items.where((n) => !n.isRead).length;

  /// ProxyProvider'dan çağrılır; build sırasında notify etmez.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _items = const [];
    _errorMessage = null;
    _isLoading = uid != null;
    if (uid == null) {
      scheduleMicrotask(_safeNotify);
      return;
    }
    _sub = _service.watchMine(uid).listen((list) {
      _items = list;
      _isLoading = false;
      _safeNotify();
    }, onError: (Object error) {
      debugPrint('Bildirimler dinlenemedi: $error');
      _isLoading = false;
      _errorMessage = 'Bildirimler yüklenemedi.';
      _safeNotify();
    });
  }

  Future<String?> markRead(AppNotification n) async {
    if (n.isRead) return null;
    return _guard(() => _service.markRead(n.id));
  }

  Future<String?> markAllRead() =>
      _guard(() => _service.markAllRead(_items.where((n) => !n.isRead).toList()));

  Future<String?> delete(AppNotification n) => _guard(() => _service.delete(n.id));

  Future<String?> _guard(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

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
