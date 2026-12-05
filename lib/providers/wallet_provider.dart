import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/wallet.dart';
import '../services/wallet_service.dart';

/// Giriş yapan kullanıcının cüzdanını canlı dinler.
class WalletProvider extends ChangeNotifier {
  WalletProvider(this._walletService);

  final WalletService _walletService;
  StreamSubscription<Wallet?>? _sub;
  String? _uid;
  bool _disposed = false;

  Wallet? _wallet;
  bool _isLoading = false;
  String? _errorMessage;

  Wallet? get wallet => _wallet;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// ProxyProvider'dan çağrılır. Build sırasında olduğu için hemen notify etmez.
  void bindUser(String? uid) {
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _sub = null;
    _wallet = null;
    _errorMessage = null;
    _isLoading = uid != null;

    if (uid == null) {
      scheduleMicrotask(_safeNotify);
      return;
    }

    _sub = _walletService.watchWallet(uid).listen(
      (wallet) {
        _wallet = wallet;
        _isLoading = false;
        _errorMessage = null;
        _safeNotify();
      },
      onError: (Object error) {
        debugPrint('Cüzdan dinlenemedi: $error');
        _isLoading = false;
        _errorMessage = 'Cüzdan yüklenemedi.';
        _safeNotify();
      },
    );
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
