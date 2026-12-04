import 'package:go_router/go_router.dart';

import '../../providers/session_provider.dart';
import '../../screens/admin/admin_home_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/moderator/moderator_home_screen.dart';
import '../../screens/not_found_screen.dart';
import '../../screens/splash_screen.dart';
import 'route_paths.dart';

/// Rol bazlı yönlendirme. Session değişince redirect yeniden çalışır.
GoRouter createRouter(SessionProvider session) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.matchedLocation;

      // 1. Oturum durumu henüz bilinmiyor
      if (!session.isInitialized) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      final isAuthRoute = RoutePaths.authRoutes.contains(location);

      // 2. Giriş yok → sadece auth ekranları
      if (!session.isLoggedIn) {
        return isAuthRoute ? null : RoutePaths.login;
      }

      // 3. Giriş var, auth/splash ekranında kalmasın
      if (isAuthRoute || location == RoutePaths.splash) {
        return RoutePaths.home;
      }

      // 4. Rol kontrolü
      if (location.startsWith(RoutePaths.admin) && !session.isAdmin) {
        return RoutePaths.home;
      }
      if (location.startsWith(RoutePaths.moderator) && !session.isStaff) {
        return RoutePaths.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.moderator,
        builder: (context, state) => const ModeratorHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.admin,
        builder: (context, state) => const AdminHomeScreen(),
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
}
