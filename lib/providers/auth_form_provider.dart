import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

/// Giriş, kayıt ve şifre sıfırlama formlarının iş mantığı.
class AuthFormProvider extends ChangeNotifier {
  AuthFormProvider(this._authService, this._userService);

  final AuthService _authService;
  final UserService _userService;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn(String email, String password) {
    return _run(() => _authService.signIn(email, password));
  }

  /// Auth hesabı → görünen ad → profil + cüzdan + 3 kredi (tek transaction)
  /// → doğrulama e-postası. Koşullar onayı kayıt anında saklanır.
  Future<bool> register(String name, String email, String password) {
    return _run(() async {
      final user = await _authService.register(email, password);
      await _authService.updateDisplayName(name);
      await _userService.ensureProfile(
        uid: user.uid,
        email: user.email ?? email.trim(),
        displayName: name,
        termsAccepted: true,
      );
      await _authService.sendEmailVerification();
    });
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() => _authService.sendPasswordReset(email));
  }

  // Ortak akış: yükleniyor → işlem → hata mesajı
  Future<bool> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Beklenmeyen bir hata oluştu.';
      debugPrint('AuthFormProvider: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
