import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_enums.dart';
import '../core/utils/app_exception.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

/// Oturumun hangi aşamada olduğu. Router buna göre yönlendirir.
enum SessionStatus { unknown, signedOut, loadingProfile, profileMissing, ready }

/// Giriş yapan kullanıcı, profili (AppUser) ve rolü. Router bunu dinler.
class SessionProvider extends ChangeNotifier {
  SessionProvider(this._authService, this._userService) {
    _authSub = _authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _authService;
  final UserService _userService;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _userSub;

  SessionStatus _status = SessionStatus.unknown;
  User? _firebaseUser;
  AppUser? _appUser;

  SessionStatus get status => _status;
  bool get isInitialized => _status != SessionStatus.unknown;
  bool get isLoggedIn => _firebaseUser != null;
  bool get isProfileReady => _status == SessionStatus.ready;
  String? get uid => _firebaseUser?.uid;
  String? get email => _firebaseUser?.email;
  AppUser? get appUser => _appUser;
  UserRole get role => _appUser?.role ?? UserRole.user;
  bool get isAdmin => role == UserRole.admin;
  bool get isStaff => role == UserRole.admin || role == UserRole.moderator;
  bool get isBanned => _appUser?.isBanned ?? false;

  /// E-postası doğrulanmamış yeni hesap: sadece doğrulama ekranını görür.
  bool get needsEmailVerification {
    final user = _firebaseUser;
    if (user == null || user.emailVerified) return false;
    final created = user.metadata.creationTime;
    return created != null && created.isAfter(AppConstants.emailVerificationSince);
  }

  /// "Doğruladım": kullanıcı bilgisini yeniler, doğrulandıysa router geçirir.
  Future<bool> reloadUser() async {
    final user = await _authService.reloadUser();
    if (user != null) _firebaseUser = user;
    notifyListeners();
    return !needsEmailVerification;
  }

  Future<void> resendVerification() => _authService.sendEmailVerification();

  /// Şifreyi değiştir: mevcut şifreyle doğrula, yenisini kaydet.
  /// Hata mesajı ya da null döner.
  Future<String?> changePassword(String current, String newPassword) async {
    try {
      await _authService.reauthenticate(current);
      await _authService.updatePassword(newPassword);
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  /// Hesap silme 1. adım: şifreyi doğrula ve süren anlaşma (bloke kredi)
  /// var mı bak. Onay penceresi ancak bu geçerse gösterilir.
  /// Hata mesajı ya da null döner.
  Future<String?> verifyForDeletion(String password) async {
    final id = uid;
    if (id == null) return 'Oturum bulunamadı.';
    try {
      await _authService.reauthenticate(password);
      final blocked = await _userService.fetchBlockedCredits(id);
      if (blocked > 0) {
        return 'Süren bir anlaşman var ($blocked kredi bloke). Önce anlaşmayı '
            'tamamla ya da iptal et.';
      }
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  /// Hesap silme 2. adım (onaydan sonra): verileri sil, en son giriş
  /// hesabını sil. Hata mesajı ya da null döner.
  Future<String?> deleteAccount() async {
    final id = uid;
    if (id == null) return 'Oturum bulunamadı.';
    try {
      // Profil silinince "profil yok" ekranına düşmesin diye dinlemeyi bırak
      await _userSub?.cancel();
      _userSub = null;
      await _userService.deleteUserData(id);
      await _authService.deleteCurrentUser();
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }

  void _onAuthChanged(User? user) {
    _userSub?.cancel();
    _userSub = null;
    _firebaseUser = user;
    _appUser = null;

    if (user == null) {
      _status = SessionStatus.signedOut;
      notifyListeners();
      return;
    }

    _status = SessionStatus.loadingProfile;
    notifyListeners();

    // Profil belgesini canlı dinle: rol/ban değişince anında yansır
    _userSub = _userService.watchUser(user.uid).listen(
      (appUser) {
        _appUser = appUser;
        _status = appUser == null
            ? SessionStatus.profileMissing
            : SessionStatus.ready;
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Profil dinlenemedi: $error');
        _status = SessionStatus.profileMissing;
        notifyListeners();
      },
    );
  }

  /// Kayıt yarıda kaldıysa profili yeniden oluşturur.
  Future<void> repairProfile() async {
    final user = _firebaseUser;
    if (user == null) return;
    var name = user.displayName?.trim() ?? '';
    if (name.isEmpty) name = (user.email ?? '').split('@').first;
    if (name.length < 2) name = 'Kullanıcı';
    if (name.length > 40) name = name.substring(0, 40);
    await _userService.ensureProfile(
      uid: user.uid,
      email: user.email ?? '',
      displayName: name,
    );
  }

  Future<void> updateProfile({
    required String displayName,
    required String city,
    required String bio,
  }) async {
    final id = uid;
    if (id == null) return;
    await _userService.updateProfile(
      uid: id,
      displayName: displayName,
      city: city,
      bio: bio,
    );
  }

  Future<void> signOut() => _authService.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _userSub?.cancel();
    super.dispose();
  }
}
