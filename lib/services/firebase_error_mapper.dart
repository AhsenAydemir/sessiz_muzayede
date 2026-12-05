import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:firebase_core/firebase_core.dart';

import '../core/utils/app_exception.dart';

/// Firebase hatalarını Türkçe AppException'a çevirir.
AppException mapFirebaseError(Object error) {
  if (error is AppException) return error;
  if (error is FirebaseAuthException) return AppException(_authMessage(error.code));
  if (error is FirebaseException) return AppException(_firestoreMessage(error.code));
  return const AppException('Beklenmeyen bir hata oluştu. Tekrar dene.');
}

String _authMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'E-posta adresi geçersiz.';
    case 'user-disabled':
      return 'Bu hesap devre dışı bırakılmış.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'E-posta veya şifre hatalı.';
    case 'email-already-in-use':
      return 'Bu e-posta ile zaten bir hesap var.';
    case 'weak-password':
      return 'Şifre çok zayıf. En az 6 karakter kullan.';
    case 'too-many-requests':
      return 'Çok fazla deneme yapıldı. Biraz sonra tekrar dene.';
    case 'network-request-failed':
      return 'İnternet bağlantısı yok.';
    case 'operation-not-allowed':
      return 'E-posta ile giriş Firebase\'de kapalı.';
    default:
      return 'Giriş işlemi başarısız ($code).';
  }
}

String _firestoreMessage(String code) {
  switch (code) {
    case 'permission-denied':
      return 'Bu işlem için yetkin yok.';
    case 'unavailable':
      return 'Sunucuya ulaşılamıyor. Bağlantını kontrol et.';
    case 'not-found':
      return 'Kayıt bulunamadı.';
    case 'aborted':
    case 'failed-precondition':
      return 'İşlem çakıştı. Tekrar dene.';
    default:
      return 'Veri işlemi başarısız ($code).';
  }
}
