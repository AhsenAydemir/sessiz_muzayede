# Ekran: Bildirimler

| | |
|---|---|
| Dosya | `lib/screens/notifications/notifications_screen.dart` |
| Rota | `/notifications (üst çubuktaki zil)` |
| Erişim | Giriş yapmış herkes |

## Amaç
Uygulama içi bildirim listesi.

## Gösterilenler
- Bildirim: ikon (türe göre), başlık, metin, tarih; okunmamışlar renkli zeminli ve noktalı
- Üstte Tümünü okundu yap
- Zilde okunmamış sayısı rozeti

## Kullanıcı işlemleri
- Dokun → okundu + ilgili ekran (anlaşma, ilan, profil...)
- Sağa/sola kaydır → sil
- Tümünü okundu yap

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: "Bildirimin yok" + "Teklif, anlaşma ve görüşme haberleri burada görünür."
- Yükleniyor / hata

## Veri ve yetki
- notifications where toUid == uid

## Kabul ölçütleri
- Karşı taraf teklif verince zilde sayı artar
