# Modül: Anlaşma ve görüşme

## Amaç ve kapsam
Kabul edilen teklifin görüşmeye dönüşmesi: görüşme planı (Online: Google Meet / Yüz yüze: uygulama içi harita + GPS),
"Hazırım" ve 1 saatlik sayaç, görüşmenin bitmesi, çift onay ve kredi aktarımı, iptal ve iade.
Cihaz özellikleri: **GPS** (`geolocator`), **uygulama içi harita** (`flutter_map` + OpenStreetMap), **pano** (Meet bağlantısı önerisi), dış uygulama açma (`url_launcher`).

## Gereksinimler
FR-5.1 – FR-5.6.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Anlaşmalar (sekme) | [screens/anlasmalar.md](screens/anlasmalar.md) |
| Anlaşma detayı | [screens/anlasma-detayi.md](screens/anlasma-detayi.md) |
| Görüşmeyi planla (alt sayfa) | [screens/gorusmeyi-planla.md](screens/gorusmeyi-planla.md) |
| Konum seç (tam ekran harita) | [screens/konum-sec.md](screens/konum-sec.md) |

## Kod
| Katman | Dosya |
|---|---|
| Service | `services/agreement_service.dart` (kabul transaction'ı, plan, hazırım, bitir, onay + aktarım, iptal + iade) |
| Provider | `providers/agreement_provider.dart` (`accept`, `saveMeeting`, `setReady`, `endSession`, `endIfOver`, `approve`, `cancel`) |
| Widget | `widgets/agreement_card.dart`, `widgets/session_countdown.dart`, `widgets/meeting_map.dart`, `widgets/meeting_location_view.dart`, `widgets/location_permission.dart` |
| Yardımcı | `core/utils/link_opener.dart` (Meet bağlantısı ayıklama ve açma), `core/utils/geo_utils.dart` |

## Koleksiyonlar
`agreements` (id = teklif id), `wallets`, `credit_transactions`, `listings`, `bids`, `notifications`.

## Diğer modüllerle ilişki
[teklifler](../teklifler/base.md) kabulüyle başlar; kredi [cuzdan](../cuzdan/base.md); bitince [degerlendirme](../degerlendirme/base.md); "Sorun var" → [moderasyon](../moderasyon/base.md); "Mesaj gönder" → [mesajlar](../mesajlar/base.md).

## Test
"Anlaşma ve görüşme", "Onay, aktarım ve değerlendirme", "12.–14. tur" (Meet uçtan uca, harita T14.x).
