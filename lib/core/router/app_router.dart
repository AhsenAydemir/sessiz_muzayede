import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../../providers/session_provider.dart';
import '../../providers/settings_provider.dart';
import '../../screens/admin/admin_catalog_screen.dart';
import '../../screens/admin/admin_home_screen.dart';
import '../../screens/admin/admin_logs_screen.dart';
import '../../screens/admin/admin_stats_screen.dart';
import '../../screens/admin/admin_users_screen.dart';
import '../../screens/agreements/agreement_detail_screen.dart';
import '../../screens/agreements/agreements_screen.dart';
import '../../screens/auth/banned_screen.dart';
import '../../screens/bids/listing_bids_screen.dart';
import '../../screens/bids/my_bids_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/chats/chat_list_screen.dart';
import '../../screens/chats/chat_screen.dart';
import '../../screens/home/explore_screen.dart';
import '../../screens/home/home_shell.dart';
import '../../screens/listings/favorites_screen.dart';
import '../../screens/listings/listing_detail_screen.dart';
import '../../screens/listings/listing_form_screen.dart';
import '../../screens/listings/my_listings_screen.dart';
import '../../screens/moderation/dispute_detail_screen.dart';
import '../../screens/moderator/moderator_home_screen.dart';
import '../../screens/listings/all_listings_screen.dart';
import '../../screens/not_found_screen.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/auth/terms_screen.dart';
import '../../screens/auth/verify_email_screen.dart';
import '../../screens/settings/change_password_screen.dart';
import '../../screens/settings/delete_account_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../screens/profile/edit_profile_screen.dart';
import '../../screens/profile/my_profile_screen.dart';
import '../../screens/profile/public_profile_screen.dart';
import '../../screens/settings/settings_screen.dart';
import '../../screens/splash_screen.dart';
import '../../screens/wallet/wallet_screen.dart';
import 'route_paths.dart';

/// Rol bazlı yönlendirme. Session her değiştiğinde redirect yeniden çalışır.
/// Tanıtım görüldüğünde de (settings) redirect yeniden çalışır.
GoRouter createRouter(SessionProvider session, SettingsProvider settings) {
  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: Listenable.merge([session, settings]),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final status = session.status;

      // 1. Oturum durumu henüz bilinmiyor
      if (status == SessionStatus.unknown) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      final isAuthRoute = RoutePaths.authRoutes.contains(location);

      // 2. Giriş yok → ilk açılışta tanıtım, sonra giriş/kayıt/şifre ekranları
      if (!session.isLoggedIn) {
        // Koşullar metni kayıt ekranından açılır
        if (location == RoutePaths.terms) return null;
        if (!settings.onboardingSeen) {
          return location == RoutePaths.onboarding ? null : RoutePaths.onboarding;
        }
        return isAuthRoute ? null : RoutePaths.login;
      }

      // 3. Giriş var ama profil henüz gelmedi
      if (status == SessionStatus.loadingProfile ||
          status == SessionStatus.profileMissing) {
        return location == RoutePaths.splash ? null : RoutePaths.splash;
      }

      // 3b. E-postasını doğrulamamış yeni hesap sadece doğrulama ekranını görür
      if (session.needsEmailVerification) {
        return location == RoutePaths.verifyEmail ? null : RoutePaths.verifyEmail;
      }

      // 4. Askıya alınmış kullanıcı sadece uyarı ekranını görür
      if (session.isBanned) {
        return location == RoutePaths.banned ? null : RoutePaths.banned;
      }

      // 5. Hazır kullanıcı giriş/açılış ekranında kalmasın
      if (isAuthRoute ||
          location == RoutePaths.splash ||
          location == RoutePaths.verifyEmail ||
          location == RoutePaths.banned) {
        return RoutePaths.home;
      }

      // 6. Rol kontrolü (rules da ayrıca korur)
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
        path: RoutePaths.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RoutePaths.verifyEmail,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        path: RoutePaths.terms,
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: RoutePaths.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.deleteAccount,
        builder: (context, state) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RoutePaths.banned,
        builder: (context, state) => const BannedScreen(),
      ),
      GoRoute(
        path: RoutePaths.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.allListings,
        builder: (context, state) => AllListingsScreen(
          initialCategoryId: state.uri.queryParameters['category'],
          initialQuery: state.uri.queryParameters['q'],
        ),
      ),
      GoRoute(
        path: RoutePaths.listingNew,
        builder: (context, state) => const ListingFormScreen(),
      ),
      GoRoute(
        path: RoutePaths.listingDetail,
        builder: (context, state) =>
            ListingDetailScreen(listingId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: RoutePaths.listingEdit,
        builder: (context, state) =>
            ListingFormScreen(listingId: state.pathParameters['id']),
      ),
      GoRoute(
        path: RoutePaths.listingBids,
        builder: (context, state) =>
            ListingBidsScreen(listingId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: RoutePaths.agreementDetail,
        builder: (context, state) =>
            AgreementDetailScreen(agreementId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: RoutePaths.chat,
        builder: (context, state) =>
            ChatScreen(conversationId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: RoutePaths.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: RoutePaths.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: RoutePaths.myBids,
        builder: (context, state) => const MyBidsScreen(),
      ),
      GoRoute(
        path: RoutePaths.myListings,
        builder: (context, state) => const MyListingsScreen(),
      ),
      GoRoute(
        path: RoutePaths.favorites,
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: RoutePaths.publicProfile,
        builder: (context, state) =>
            PublicProfileScreen(uid: state.pathParameters['uid'] ?? ''),
      ),
      GoRoute(
        path: RoutePaths.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: RoutePaths.moderator,
        builder: (context, state) => const ModeratorHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.admin,
        builder: (context, state) => const AdminHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminCatalog,
        builder: (context, state) => const AdminCatalogScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminUsers,
        builder: (context, state) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminStats,
        builder: (context, state) => const AdminStatsScreen(),
      ),
      GoRoute(
        path: RoutePaths.adminLogs,
        builder: (context, state) => const AdminLogsScreen(),
      ),
      GoRoute(
        path: RoutePaths.disputeDetail,
        builder: (context, state) =>
            DisputeDetailScreen(disputeId: state.pathParameters['id'] ?? ''),
      ),
      // Alt gezinme çubuklu 4 sekme
      // Sadece seçili sekme ağaçta tutulur: sekme değişince öbürü kapanır,
      // geri dönülünce sayfa en üstten açılır (kaydırma yeri hatırlanmaz).
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            children[navigationShell.currentIndex],
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.home,
              builder: (context, state) => const ExploreScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.agreements,
              builder: (context, state) => const AgreementsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.chats,
              builder: (context, state) => const ChatListScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RoutePaths.profile,
              builder: (context, state) => const MyProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
    errorBuilder: (context, state) => const NotFoundScreen(),
  );
}
