import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/app_exception.dart';
import 'firebase_error_mapper.dart';

/// FirebaseAuth işlemleri: giriş, kayıt, e-posta doğrulama, şifre sıfırlama,
/// hesap silme, çıkış.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  // Hesabı oluşturur; kullanıcı otomatik giriş yapmış olur
  Future<User> register(String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw const AppException('Hesap oluşturulamadı.');
      return user;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> updateDisplayName(String name) async {
    try {
      await _auth.currentUser?.updateDisplayName(name.trim());
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Doğrulama linki gönderir (Türkçe e-posta).
  Future<void> sendEmailVerification() async {
    try {
      await _auth.setLanguageCode('tr');
      await _auth.currentUser?.sendEmailVerification();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Kullanıcı bilgisini sunucudan yeniler (emailVerified güncellensin).
  Future<User?> reloadUser() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser;
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Hassas işlem öncesi şifreyle yeniden doğrulama (hesap silme).
  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AppException('Oturum bulunamadı. Tekrar giriş yap.');
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    } on FirebaseAuthException catch (e) {
      // Burada sadece şifre soruluyor: "e-posta veya şifre" demeyelim
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AppException('Şifre hatalı.');
      }
      throw mapFirebaseError(e);
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Şifreyi değiştir (önce reauthenticate).
  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  /// Giriş hesabını kalıcı olarak siler (önce reauthenticate).
  Future<void> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.setLanguageCode('tr');
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw mapFirebaseError(e);
    }
  }

  Future<void> signOut() => _auth.signOut();
}
