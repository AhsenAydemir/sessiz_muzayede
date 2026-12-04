/// Tüm go_router yolları tek yerde.
class RoutePaths {
  RoutePaths._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/';
  static const String moderator = '/moderator';
  static const String admin = '/admin';

  // Giriş yapmamış kullanıcının girebildiği yollar
  static const Set<String> authRoutes = {login, register, forgotPassword};
}
