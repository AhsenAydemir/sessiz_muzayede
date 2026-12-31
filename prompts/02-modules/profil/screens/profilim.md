# Ekran: Profil (kendi profilim)

| | |
|---|---|
| Dosya | `lib/screens/profile/my_profile_screen.dart` |
| Rota | `/profile (alt menü: Profil)` |
| Erişim | Kullanıcı, moderatör, yönetici |

## Amaç
Başkalarının gördüğü profil + sadece sahibine görünen cüzdan ve menü.

## Gösterilenler
- Üst: kredi rozeti, zil, ayarlar
- Fotoğraf (kamera rozetiyle), ad, e-posta, rol etiketi, şehir, üyelik tarihi, hakkında
- Profili düzenle
- Cüzdanım: Harcanabilir / Blokede, Hareketler ›
- Menü: Teklifler, İlanlarım, Favorilerim; moderatöre Moderatör paneli, yöneticiye Admin paneli; en altta Çıkış yap
- İlanlarım (açık ilanlar, Tümü)
- Değerlendirmeler (ortalama + liste)

## Kullanıcı işlemleri
- Fotoğrafa dokun → Fotoğrafı görüntüle / Kamerayla çek / Galeriden seç / Fotoğrafı kaldır
- Profili düzenle → /profile/edit
- Hareketler → /wallet
- Menü öğeleri ilgili ekranlara
- Çıkış yap (onaylı)

## Doğrulama ve hata mesajları
- Kamera izni reddedildi: "Kamera izni kapalı" + Ayarları aç
- Fotoğraf yüklenemedi: SnackBar

## Durumlar (yükleniyor / boş / hata)
- İlan yoksa: "Açık ilanın yok. Bildiğin bir şeyi öğretmek için ortadaki + ile ilan ver."
- Değerlendirme yoksa boş durum
- Yükleniyor / hata: bölüm bazında

## Veri ve yetki
- users/{uid}, avatars/{uid}, wallets/{uid}, listings (ownerId), reviews (revieweeId)
- Panel menüleri rol kontrolüyle gösterilir; ekranlar router ve rules ile ayrıca korunur

## Kabul ölçütleri
- Kamerayla çekilen fotoğraf bütün avatarlarda görünür
- Normal kullanıcı panel menülerini görmez
