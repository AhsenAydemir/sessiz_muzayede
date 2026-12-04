import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_enums.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

/// Oturum durumu: giriş var mı, rol ne. Router bunu dinler.
class SessionProvider extends ChangeNotifier {
    SessionProvider(this._authService, this._userService) {
    _authSub = _authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _authService;
  final UserService _userService;
  StreamSubscription<User?>? _authSub;

  bool _initialized = false;
  User? _firebaseUser;
  UserRole _role = UserRole.user;

  bool get isInitialized => _initialized;
  bool get isLoggedIn => _firebaseUser != null;
  String? get uid => _firebaseUser?.uid;
  String? get email => _firebaseUser?.email;
  UserRole get role => _role;
  bool get isAdmin => _role == UserRole.admin;
  bool get isStaff => _role == UserRole.admin || _role == UserRole.moderator;

  Future<void> _onAuthChanged(User? user) async {
    _firebaseUser = user;
    _role = UserRole.user;
    if (user != null) {
      try {
        _role = await _userService.fetchRole(user.uid);
      } catch (e) {
        // Rol okunamazsa en düşük yetki
        debugPrint('Rol okunamadı: $e');
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> signOut() => _authService.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
