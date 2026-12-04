import 'package:firebase_auth/firebase_auth.dart';

/// FirebaseAuth sarmalayıcısı. Aşama 2'de kayıt/giriş eklenir.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signOut() => _auth.signOut();
}
