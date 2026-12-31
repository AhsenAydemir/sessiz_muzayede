# Ekran: Favorilerim

| | |
|---|---|
| Dosya | `lib/screens/listings/favorites_screen.dart` |
| Rota | `/favorites` |
| Erişim | Giriş yapmış herkes |

## Amaç
Takip edilen ilanlar.

## Gösterilenler
- Favori ilan kartları, "{tarih} tarihinde eklendi"

## Kullanıcı işlemleri
- Kaydır ya da kalbe bas → "Favorilerden çıkarıldı."
- İlana dokun → detay

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Favorin yok" + "İlanlardaki kalbe dokunarak takip etmek istediklerini buraya ekle."

## Veri ve yetki
- favorites where uid == me (sadece sahibi okur/siler)

## Kabul ölçütleri
- Kalp her ekranda aynı durumu gösterir
