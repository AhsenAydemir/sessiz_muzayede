# Ekran: Uyuşmazlık detayı

| | |
|---|---|
| Dosya | `lib/screens/moderation/dispute_detail_screen.dart` |
| Rota | `/disputes/:id` |
| Erişim | Anlaşmanın tarafları (okur), moderatör, yönetici |

## Amaç
Uyuşmazlığın ayrıntısı ve yetkili işlemleri.

## Gösterilenler
- Sebep, açıklama, açan taraf, durum, "Kredi bloke bekliyor"
- Anlaşmayı aç
- Yetkili işlemleri bölümü (sadece personel)
- Moderatör notu, karar ve karar notu

## Kullanıcı işlemleri
- Moderatör: İncelemeye al (not zorunlu: "Taraflarla konuştun mu, ne gördün?") → "İncelemeye alındı."
- Yönetici: Teklif verene iade et / İlan sahibine aktar (not zorunlu, onaylı) → "Kredi iade edildi." / "Kredi aktarıldı."
- Moderatöre: "Kredi kararını yönetici verir."

## Doğrulama ve hata mesajları
- "Kısa bir not yaz"
- "Karar kaydedilemedi."

## Durumlar (yükleniyor / boş / hata)
- Yükleniyor / hata

## Veri ve yetki
- disputes update (rules: moderatör in_review; yönetici karar + kredi transaction)

## Kabul ölçütleri
- Kararla kredi tek seferde iade ya da aktarılır; ikinci karar verilemez
