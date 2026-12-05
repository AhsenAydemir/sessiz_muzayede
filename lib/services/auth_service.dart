import 'package:firebase_auth/firebase_auth.dart';

import '../core/utils/app_exception.dart';
import 'firebase_error_mapper.dart';

/// FirebaseAuth işlemleri: giriş, kayıt, şifre sıfırlama, çıkış.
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
