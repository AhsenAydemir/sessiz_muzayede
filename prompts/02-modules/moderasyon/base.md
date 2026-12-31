# Modül: Moderasyon (şikâyet ve uyuşmazlık)

## Amaç ve kapsam
Topluluk güvenliği: kullanıcıların ilan, kullanıcı ve değerlendirme şikâyet etmesi; anlaşmada "Sorun var" ile uyuşmazlık açması;
moderatörün şikâyetleri çözmesi, ilanları gizlemesi ve uyuşmazlığı incelemesi; yöneticinin kredi kararı vermesi.

## Gereksinimler
FR-3.6, FR-10.1 – FR-10.3.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Moderatör paneli | [screens/moderator-paneli.md](screens/moderator-paneli.md) |
| Uyuşmazlık detayı | [screens/uyusmazlik-detayi.md](screens/uyusmazlik-detayi.md) |
| Şikâyet et (alt sayfa) | [screens/sikayet-et.md](screens/sikayet-et.md) |
| Sorun bildir (alt sayfa) | [screens/sorun-bildir.md](screens/sorun-bildir.md) |

## Kod
`services/moderation_service.dart`, `providers/moderation_provider.dart`, `widgets/report_sheet.dart`, `widgets/dispute_sheet.dart`;
ilan gizleme `providers/listing_provider.dart`; kayıt `admin_logs`.

## Koleksiyonlar
`reports`, `disputes` (id = agreementId), `agreements`, `listings.isHidden`, `wallets`, `credit_transactions`, `admin_logs`, `notifications`.

## Yetki
Moderatör ve yönetici (personel) görür; **kredi kararı sadece yönetici**. Ayrıntı: [../../01-security/authorization.md](../../01-security/authorization.md).
