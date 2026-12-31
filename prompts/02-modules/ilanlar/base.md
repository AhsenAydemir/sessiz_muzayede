# Modül: İlanlar (Keşfet, arama, ilan yönetimi)

## Amaç ve kapsam
Bildiğini öğretmek isteyenin ilan vermesi ve öğrenmek isteyenin ilanı bulması: Keşfet, arama (kişi + ilan),
kategoriler, tüm açık ilanlar ve filtreler, ilan detayı, ilan ver/düzenle, ilanlarım, favoriler, moderatörün ilan gizlemesi.

## Gereksinimler
FR-3.1 – FR-3.6.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Ana iskelet (alt menü) | [screens/ana-iskelet.md](screens/ana-iskelet.md) |
| Keşfet | [screens/kesfet.md](screens/kesfet.md) |
| Tüm açık ilanlar | [screens/tum-acik-ilanlar.md](screens/tum-acik-ilanlar.md) |
| İlan detayı | [screens/ilan-detayi.md](screens/ilan-detayi.md) |
| İlan ver / düzenle | [screens/ilan-ver.md](screens/ilan-ver.md) |
| İlanlarım | [screens/ilanlarim.md](screens/ilanlarim.md) |
| Favorilerim | [screens/favorilerim.md](screens/favorilerim.md) |

## Kod
| Katman | Dosya |
|---|---|
| Service | `services/listing_service.dart` (ilan, favori), `services/catalog_service.dart` |
| Provider | `providers/listing_provider.dart`, `providers/favorite_provider.dart`, `providers/catalog_provider.dart` |
| Yardımcı | `core/utils/listing_filter.dart`, `core/utils/people_search.dart`, `core/utils/text_search.dart` |
| Widget | `widgets/listing_card.dart` (+ `FavoriteHeartButton`), `widgets/skill_picker_field.dart`, `widgets/credit_stepper.dart`, `widgets/search_field.dart` |

## Koleksiyonlar
`listings`, `favorites`, `categories`, `skills`; okuma: `users`, `reviews` (kişi araması).

## Diğer modüllerle ilişki
İlan detayından [teklifler](../teklifler/base.md) (Teklif ver, Gelen teklifler); kabulde ilan [anlasma](../anlasma/base.md)'ya geçer;
"İlanı şikâyet et" → [moderasyon](../moderasyon/base.md); katalog [yonetim](../yonetim/base.md)'den yönetilir.

## Test
"İlanlar", "8. tur", "13. tur" (teklif sayısı, kalp) bölümleri.
