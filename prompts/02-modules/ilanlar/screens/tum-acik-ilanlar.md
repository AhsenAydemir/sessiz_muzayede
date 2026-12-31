# Ekran: Tüm açık ilanlar

| | |
|---|---|
| Dosya | `lib/screens/listings/all_listings_screen.dart` |
| Rota | `/listings?category=&q=` |
| Erişim | Giriş yapmış herkes |

## Amaç
Açık ilanların tamamı; arama, hızlı filtre ve kategori seçimiyle.

## Gösterilenler
- Arama "İlanlarda ara"
- Hızlı filtreler: Yeni, 3 krediden başlayan, Son 2 gün
- Kategori çipleri (Tüm kategoriler)
- "{n} ilan" ve ilan kartları (kalp, en az kredi, teklif sayısı)

## Kullanıcı işlemleri
- Filtre / kategori seç
- İlana dokun → detay
- Kalbe dokun → favori

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Uyan ilan yok" + filtreleri değiştir önerisi
- Hata: "İlanlar yüklenemedi. Bağlantını kontrol et."

## Veri ve yetki
- listings where status == open, isHidden == false; filtre ve arama istemcide

## Kabul ölçütleri
- Keşfet'ten gelen kategori ve arama bu ekranda seçili açılır
