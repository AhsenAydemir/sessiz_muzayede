/// Kullanıcı rolleri. Firestore'da enum adıyla saklanır.
enum UserRole {
  user('Kullanıcı'),
  moderator('Moderatör'),
  admin('Yönetici');

  const UserRole(this.label);
  final String label;

  String get value => name;

  static UserRole fromValue(String? value) => UserRole.values.firstWhere(
        (e) => e.name == value,
        orElse: () => UserRole.user,
      );
}

/// İlan durumu.
enum ListingStatus {
  open('open', 'Açık'),
  inAgreement('in_agreement', 'Anlaşmada'),
  completed('completed', 'Tamamlandı'),
  cancelled('cancelled', 'İptal'),
  expired('expired', 'Süresi doldu');

  const ListingStatus(this.value, this.label);
  final String value;
  final String label;

  static ListingStatus fromValue(String? value) => ListingStatus.values
      .firstWhere((e) => e.value == value, orElse: () => ListingStatus.open);
}

/// Teklif tipi. Her teklif bir ilana verilir ('listing'). Alan, eski
/// test kayıtlarındaki 'direct' (kaldırılan doğrudan talep) tiplerini
/// ayırt etmek ve sorguda dışarıda bırakmak için tutulur.
enum BidType {
  listing('listing');

  const BidType(this.value);
  final String value;

  static BidType fromValue(String? value) => BidType.values
      .firstWhere((e) => e.value == value, orElse: () => BidType.listing);
}

/// Teklif durumu.
enum BidStatus {
  pending('pending', 'Bekliyor'),
  accepted('accepted', 'Kabul edildi'),
  rejected('rejected', 'Reddedildi'),
  countered('countered', 'Karşı teklif'),
  withdrawn('withdrawn', 'Geri çekildi');

  const BidStatus(this.value, this.label);
  final String value;
  final String label;

  static BidStatus fromValue(String? value) => BidStatus.values
      .firstWhere((e) => e.value == value, orElse: () => BidStatus.pending);
}

/// Anlaşma durumu.
enum AgreementStatus {
  active('active', 'Görüşme bekliyor'),
  inSession('in_session', 'Görüşmede'),
  delivered('delivered', 'Görüşme bitti'),
  completed('completed', 'Tamamlandı'),
  cancelled('cancelled', 'İptal'),
  disputed('disputed', 'Uyuşmazlık');

  const AgreementStatus(this.value, this.label);
  final String value;
  final String label;

  static AgreementStatus fromValue(String? value) => AgreementStatus.values
      .firstWhere((e) => e.value == value, orElse: () => AgreementStatus.active);
}

/// Kredi hareketi türü.
enum TxType {
  welcome('welcome', 'Hoş geldin'),
  block('block', 'Bloke'),
  refund('refund', 'İade'),
  transfer('transfer', 'Aktarım');

  const TxType(this.value, this.label);
  final String value;
  final String label;

  static TxType fromValue(String? value) => TxType.values
      .firstWhere((e) => e.value == value, orElse: () => TxType.welcome);
}

/// Uyuşmazlık durumu.
enum DisputeStatus {
  open('open', 'Açık'),
  inReview('in_review', 'İnceleniyor'),
  resolvedRefund('resolved_refund', 'İade edildi'),
  resolvedTransfer('resolved_transfer', 'Aktarıldı');

  const DisputeStatus(this.value, this.label);
  final String value;
  final String label;

  static DisputeStatus fromValue(String? value) => DisputeStatus.values
      .firstWhere((e) => e.value == value, orElse: () => DisputeStatus.open);
}

/// Şikâyet durumu.
enum ReportStatus {
  open('open', 'Açık'),
  resolved('resolved', 'Çözüldü'),
  dismissed('dismissed', 'Reddedildi');

  const ReportStatus(this.value, this.label);
  final String value;
  final String label;

  static ReportStatus fromValue(String? value) => ReportStatus.values
      .firstWhere((e) => e.value == value, orElse: () => ReportStatus.open);
}

/// Görüşme şekli (anlaşmada seçilir).
enum MeetingType {
  online('online', 'Online'),
  inPerson('in_person', 'Yüz yüze');

  const MeetingType(this.value, this.label);
  final String value;
  final String label;

  static MeetingType? fromValue(String? value) {
    for (final e in MeetingType.values) {
      if (e.value == value) return e;
    }
    return null;
  }
}

/// Uyuşmazlık sebebi.
enum DisputeReason {
  notDelivered('not_delivered', 'Görüşme yapılmadı'),
  poorQuality('poor_quality', 'Beklentimi karşılamadı'),
  noResponse('no_response', 'Karşı taraf yanıt vermiyor'),
  other('other', 'Diğer');

  const DisputeReason(this.value, this.label);
  final String value;
  final String label;

  static DisputeReason fromValue(String? value) => DisputeReason.values
      .firstWhere((e) => e.value == value, orElse: () => DisputeReason.other);
}

/// Şikâyet sebebi.
enum ReportReason {
  spam('spam', 'Spam ya da reklam'),
  abuse('abuse', 'Hakaret ya da taciz'),
  fraud('fraud', 'Dolandırıcılık'),
  inappropriate('inappropriate', 'Uygunsuz içerik'),
  other('other', 'Diğer');

  const ReportReason(this.value, this.label);
  final String value;
  final String label;

  static ReportReason fromValue(String? value) => ReportReason.values
      .firstWhere((e) => e.value == value, orElse: () => ReportReason.other);
}

/// Şikâyet edilen şeyin türü.
enum ReportTarget {
  listing('listing', 'İlan'),
  user('user', 'Kullanıcı'),
  review('review', 'Değerlendirme');

  const ReportTarget(this.value, this.label);
  final String value;
  final String label;

  static ReportTarget fromValue(String? value) => ReportTarget.values
      .firstWhere((e) => e.value == value, orElse: () => ReportTarget.listing);
}
