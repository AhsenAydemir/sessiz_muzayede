# Modül: Teklifler (kapalı teklif)

## Amaç ve kapsam
Öğrenmek isteyenin ilana kapalı kredi teklifi vermesi; ilan sahibinin teklifleri görüp birini kabul etmesi ya da reddetmesi.
Sessiz müzayede: teklif verenler birbirinin tutarını göremez.

## Gereksinimler
FR-4.1 – FR-4.5.

## Ekranlar
| Ekran | Dosya |
|---|---|
| Teklif ver (alt sayfa) | [screens/teklif-ver.md](screens/teklif-ver.md) |
| Gelen teklifler (ilan sahibi) | [screens/gelen-teklifler.md](screens/gelen-teklifler.md) |
| Teklifler (gönderdiklerim / bana gelen) | [screens/tekliflerim.md](screens/tekliflerim.md) |

## Kod
`services/bid_service.dart` (`placeListingBid` transaction, `editBid`, `withdraw`, `reject`), `providers/bid_provider.dart`,
kabul: `providers/agreement_provider.dart` (anlaşma oluşturma), `widgets/credit_offer_sheet.dart`, `widgets/bid_tile.dart`.

## Koleksiyonlar
`bids` (id: `{listingId}_{bidderUid}`), `listings.bidCount`, `notifications`.

## Diğer modüllerle ilişki
Kabul edilen teklif [anlasma](../anlasma/base.md) olur ve [cuzdan](../cuzdan/base.md)'da bloke oluşturur. Yeni teklif / kabul / ret [bildirimler](../bildirimler/base.md)'e yazılır.

## Test
"Teklifler", "8. tur", "13. tur" (T13.5, T13.7).
