/// Uygulama genelindeki sabit değerler.
class AppConstants {
  AppConstants._();

  static const String appName = 'Sessiz Müzayede';
  static const String appVersion = '1.1.0';
  // Kayıtta verilen hoş geldin kredisi
  static const int welcomeCredits = 3;
  static const int minCredits = 1;
  static const int maxCredits = 40;
  static const int maxListingDays = 30;
  static const int maxBidMessageLength = 500;
  // Bu tarihten sonra açılan hesaplar e-postasını doğrulamadan uygulamaya
  // giremez (öncekiler test hesapları; uydurma e-postalı olabilir).
  static final DateTime emailVerificationSince = DateTime.utc(2026, 12, 23, 12);
}
