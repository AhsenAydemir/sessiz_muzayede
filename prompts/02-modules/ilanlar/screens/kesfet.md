# Ekran: Keşfet

| | |
|---|---|
| Dosya | `lib/screens/home/explore_screen.dart` |
| Rota | `/` |
| Erişim | Giriş yapmış herkes |

## Amaç
Arama, tüm açık ilanlara giriş ve kategoriler.

## Gösterilenler
- Üst çubuk: avatar + ad, kredi rozeti, zil, favoriler (kalp)
- Arama kutusu "Beceri ya da kişi ara"
- Sarı kutu "Tüm açık ilanlar" + "{n} ilan teklif bekliyor"
- Kategoriler ızgarası (renkli kutular, ikon, ad, beceri örnekleri)
- Arama yazılınca: Kişiler ({n}) ve İlanlar ({n}) bölümleri

## Kullanıcı işlemleri
- Arama yaz → sonuçlar canlı süzülür
- Kişiye dokun → profili
- İlana dokun → ilan detayı
- Tümünü gör → /listings?q=
- Tüm açık ilanlar → /listings
- Kategoriye dokun → /listings?category=

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Kişi yok: "Bu ada uyan kişi yok."
- İlan yok: "Bu aramaya uyan ilan yok" + "Bildiğin bir şeyse ortadaki + ile sen ilan ver."
- Kategori yok: "Henüz kategori yok"
- Hata: "Kişiler yüklenemedi." / "İlanlar yüklenemedi."

## Veri ve yetki
- listings (open, gizli değil), users, reviews, categories, skills

## Kabul ölçütleri
- Keşfet'te ilan listesi yoktur; ilanlar arama, kategori ya da Tüm açık ilanlar ile açılır
