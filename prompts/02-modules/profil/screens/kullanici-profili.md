# Ekran: Başkasının profili

| | |
|---|---|
| Dosya | `lib/screens/profile/public_profile_screen.dart` |
| Rota | `/users/:uid` |
| Erişim | Giriş yapmış herkes |

## Amaç
Başka bir kullanıcının herkese açık profili.

## Gösterilenler
- Fotoğraf, ad, şehir, "{tarih} tarihinden beri üye", hakkında
- Açık ilanları
- Değerlendirmeler

## Kullanıcı işlemleri
- Mesaj gönder → sohbet oluşturur/açar
- Şikâyet et → şikâyet alt sayfası (hedef: kullanıcı)
- İlana dokun → ilan detayı

## Doğrulama ve hata mesajları
- "Sohbet açılamadı."

## Durumlar (yükleniyor / boş / hata)
- Kullanıcı yoksa: "Kullanıcı bulunamadı"
- Yükleniyor / hata

## Veri ve yetki
- users/{uid} (herkes okur), listings, reviews, conversations create

## Kabul ölçütleri
- Kendi profilimi bu ekrandan açarsam Mesaj gönder ve Şikâyet et görünmez, başlık "İlanlarım" olur
