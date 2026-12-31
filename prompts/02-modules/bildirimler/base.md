# Modül: Bildirimler (uygulama içi)

## Amaç ve kapsam
Teklif, anlaşma, görüşme, değerlendirme ve uyuşmazlık olaylarını kullanıcıya uygulama içinde bildirir.
**Push bildirim yoktur** (gönderim sunucu ister; bkz. 00-proje/01-genel-bakis.md §6).

## Gereksinimler
FR-8.1.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Bildirimler | [screens/bildirimler.md](screens/bildirimler.md) |

## Kod
`services/notification_service.dart` (`send` hatayı yutar: bildirim yazılamasa da asıl işlem başarılı sayılır),
`providers/notification_provider.dart` (canlı, okunmamış sayısı), `widgets/notification_bell.dart`.

## Koleksiyonlar
`notifications`.
