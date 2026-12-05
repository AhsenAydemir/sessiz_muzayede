/// Kullanıcıya gösterilecek Türkçe mesajlı hata.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
