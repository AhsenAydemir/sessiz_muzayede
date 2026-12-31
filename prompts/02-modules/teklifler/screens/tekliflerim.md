# Ekran: Teklifler

| | |
|---|---|
| Dosya | `lib/screens/bids/my_bids_screen.dart` |
| Rota | `/bids` |
| Erişim | Giriş yapmış herkes |

## Amaç
Gönderdiğim ve ilanlarıma gelen teklifler.

## Gösterilenler
- Sekmeler: Gönderdiklerim, Bana gelen
- Teklif kartı: ilan başlığı, kredi, durum rozeti

## Kullanıcı işlemleri
- Teklife dokun → ilan detayı / gelen teklifler
- Bekleyen teklifimi düzenle / geri çek

## Doğrulama ve hata mesajları
- —

## Durumlar (yükleniyor / boş / hata)
- Boş: her sekmede açıklamalı boş durum
- Hata / yükleniyor

## Veri ve yetki
- bids where createdBy == uid / providerId == uid

## Kabul ölçütleri
- Durum değişince liste canlı güncellenir
