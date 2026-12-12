/// Tüm go_router yolları tek yerde.
class RoutePaths {
  RoutePaths._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String banned = '/banned';

  // Alt gezinme sekmeleri
  static const String home = '/';
  static const String agreements = '/agreements';
  static const String chats = '/chats';
  static const String profile = '/profile';

  static const String editProfile = '/profile/edit';
  static const String mySkills = '/profile/skills';
  static const String myServices = '/profile/services';
  static const String serviceNew = '/profile/services/new';
  static const String serviceEdit = '/profile/services/:id/edit';
  static const String publicProfile = '/users/:uid';
  static const String settings = '/settings';

  // İlanlar ('new' yolu ':id' yolundan önce tanımlanır)
  static const String listingNew = '/listings/new';
  static const String listingDetail = '/listings/:id';
  static const String listingEdit = '/listings/:id/edit';
  static const String listingBids = '/listings/:id/bids';
  static const String myBids = '/bids';
  // Anlaşma detayı sekme dışında açılır (alt menü gizli)
  static const String agreementDetail = '/agreement/:id';
  static const String chat = '/chat/:id';
  static const String notifications = '/notifications';
  static const String wallet = '/wallet';
  static const String myListings = '/my-listings';
  static const String favorites = '/favorites';

  static const String moderator = '/moderator';
  static const String admin = '/admin';
  static const String adminCatalog = '/admin/catalog';
  static const String adminUsers = '/admin/users';
  static const String adminStats = '/admin/stats';
  static const String adminLogs = '/admin/logs';
  static const String disputeDetail = '/disputes/:id';

  // Parametreli yol üreticileri
  static String serviceEditPath(String id) => '/profile/services/$id/edit';
  static String publicProfilePath(String uid) => '/users/$uid';
  static String listingDetailPath(String id) => '/listings/$id';
  static String listingEditPath(String id) => '/listings/$id/edit';
  static String listingBidsPath(String id) => '/listings/$id/bids';
  static String agreementDetailPath(String id) => '/agreement/$id';
  static String chatPath(String id) => '/chat/$id';
  static String disputeDetailPath(String id) => '/disputes/$id';

  // Giriş yapmamış kullanıcının girebildiği yollar
  static const Set<String> authRoutes = {login, register, forgotPassword};
}
