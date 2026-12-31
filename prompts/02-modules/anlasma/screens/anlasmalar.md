# Ekran: Anlaşmalar

| | |
|---|---|
| Dosya | `lib/screens/agreements/agreements_screen.dart` |
| Rota | `/agreements (alt menü: Anlaşma)` |
| Erişim | Giriş yapmış herkes |

## Amaç
Taraf olduğum anlaşmalar: Süren ve Biten sekmeleri.

## Gösterilenler
- Anlaşma kartı: karşı taraf, bakana göre rol yazısı, başlık, durum rozeti (Görüşme bekliyor / Görüşmede / Görüşme bitti / Tamamlandı / İptal / Uyuşmazlık), sıradaki adım, kredi

## Kullanıcı işlemleri
- Karta dokun → anlaşma detayı

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Süren anlaşman yok" / "Biten anlaşma yok"
- Hata: "Anlaşmalar yüklenemedi."

## Veri ve yetki
- agreements where participants contains uid (rules: taraflar ve personel)

## Kabul ölçütleri
- Durum değişince kart canlı güncellenir
