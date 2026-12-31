# Ekran: Gelen teklifler

| | |
|---|---|
| Dosya | `lib/screens/bids/listing_bids_screen.dart` |
| Rota | `/listings/:id/bids` |
| Erişim | Sadece ilan sahibi (ve personel) |

## Amaç
İlana gelen kapalı teklifleri görüp birini seçmek.

## Gösterilenler
- Teklifler en yüksek kredi üstte: teklif verenin adı/avatarı, kredi, mesaj, durum

## Kullanıcı işlemleri
- Kabul et (onaylı) → anlaşma oluşur, teklif verenin kredisi bloke, diğer teklifler reddedilir, anlaşma ekranı açılır
- Reddet (onaylı)
- Teklif verenin profiline git

## Doğrulama ve hata mesajları
- Teklif verenin bakiyesi artık yetmiyorsa kabul reddedilir (rules)

## Durumlar (yükleniyor / boş / hata)
- Boş: henüz teklif yok
- Hata / yükleniyor

## Veri ve yetki
- bids where listingId == id (rules: providerId == uid ya da personel)

## Kabul ölçütleri
- Başka bir teklif veren bu ekranı ve diğer tutarları göremez
