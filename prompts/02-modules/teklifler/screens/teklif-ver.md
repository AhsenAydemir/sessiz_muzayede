# Ekran: Teklif ver (alt sayfa)

| | |
|---|---|
| Dosya | `lib/widgets/credit_offer_sheet.dart (ilan detayından açılır)` |
| Rota | `alt sayfa` |
| Erişim | Aktif kullanıcı, ilan sahibi değil |

## Amaç
İlana kapalı kredi teklifi vermek, bekleyen teklifi düzenlemek ya da geri çekilen teklifi yenilemek.

## Gösterilenler
- Başlık "Teklif ver" / "Yeniden teklif ver"
- Kredi seçici (en az kredi … harcanabilir bakiye)
- Mesaj (isteğe bağlı, 500; ipucu: "Seviyen, neyi öğrenmek istediğin, ne zaman müsait olduğun...")
- Teklifi gönder

## Kullanıcı işlemleri
- Teklifi gönder → "Teklifin gönderildi."

## Doğrulama ve hata mesajları
- "Kredin yetmiyor: {x} kredi teklif etmek için {y} kredin var."
- En az kredinin altı seçilemez
- Klavye açılınca içerik kaydırılır (taşma yok)

## Durumlar (yükleniyor / boş / hata)
- Gönderirken buton yükleniyor
- Hata: SnackBar

## Veri ve yetki
- bids create/update (transaction) + listings.bidCount; rules: kendi ilanı değil, minCredits, canAfford

## Kabul ölçütleri
- Geri çek → tekrar teklif ver yetki hatası vermez; sayı artmaz
