/// Firestore koleksiyon adları. String'i elle yazma, bunları kullan.
class FirestoreCollections {
  FirestoreCollections._();

  static const String users = 'users';
  static const String wallets = 'wallets';
  static const String creditTransactions = 'credit_transactions';
  static const String categories = 'categories';
  static const String skills = 'skills';
  static const String userSkills = 'user_skills';
  static const String services = 'services';
  static const String listings = 'listings';
  static const String bids = 'bids';
  static const String counterOffers = 'counter_offers';
  static const String agreements = 'agreements';
  static const String deliveries = 'deliveries';
  static const String reviews = 'reviews';
  static const String conversations = 'conversations';
  // conversations/{id}/messages alt koleksiyonu
  static const String messages = 'messages';
  static const String notifications = 'notifications';
  static const String disputes = 'disputes';
  static const String reports = 'reports';
  static const String adminLogs = 'admin_logs';
  static const String favorites = 'favorites';
  // Profil fotoğrafı (küçük JPEG, base64). Storage Blaze istediği için Firestore'da.
  static const String avatars = 'avatars';
}
