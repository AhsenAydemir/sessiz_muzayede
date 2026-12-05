/// Form doğrulayıcıları. null dönerse alan geçerli.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'E-posta gerekli';
    if (!_emailRegex.hasMatch(v)) return 'Geçerli bir e-posta gir';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Şifre gerekli';
    if (v.length < 6) return 'Şifre en az 6 karakter olmalı';
    return null;
  }

  static String? displayName(String? value) {
    final v = value?.trim() ?? '';
    if (v.length < 2) return 'Ad en az 2 karakter olmalı';
    if (v.length > 40) return 'Ad en fazla 40 karakter olabilir';
    return null;
  }

  // Boş bırakılabilen, uzunluk sınırlı alan
  static String? optionalMax(String? value, int max) {
    final v = value?.trim() ?? '';
    if (v.length > max) return 'En fazla $max karakter';
    return null;
  }
}
