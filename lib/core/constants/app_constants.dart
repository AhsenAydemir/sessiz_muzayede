/// Uygulama genelindeki sabit değerler.
class AppConstants {
  AppConstants._();

  static const String appName = 'Sessiz Müzayede';
  static const String appVersion = '1.0.0';
  // Kayıtta verilen hoş geldin kredisi (1 kredi = 1 saat)
  static const int welcomeCredits = 3;
  static const int minCredits = 1;
  static const int maxCredits = 40;
  static const int maxListingDays = 30;
  static const int maxBidMessageLength = 500;
  // Profilde en çok kaç beceri etiketi (rules ile aynı)
  static const int maxProfileSkills = 10;
}
