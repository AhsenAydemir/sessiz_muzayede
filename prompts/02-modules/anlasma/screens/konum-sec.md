# Ekran: Konum seç

| | |
|---|---|
| Dosya | `lib/screens/agreements/location_picker_screen.dart` |
| Rota | `Navigator.push (tam ekran, sonuç döndürür)` |
| Erişim | Sadece ilan sahibi (görüşme planlarken) |

## Amaç
Buluşma yerini uygulama içindeki haritadan seçmek; harita telefonun GPS konumunda açılır.

## Gösterilenler
- OpenStreetMap haritası (döndürme kapalı)
- Benim konumum: mavi nokta
- Seçilen yer: kırmızı iğne
- Üstte yönerge: "Buluşma yerine dokun." / "Yeri değiştirmek için başka bir noktaya dokun."
- Sağ altta Konumum butonu
- Altta Bu konumu kullan
- Sol altta "© OpenStreetMap katkıcıları"

## Kullanıcı işlemleri
- Haritaya dokun → iğne oraya taşınır
- Konumum → GPS konumuna gider
- Bu konumu kullan → seçilen nokta forma döner

## Doğrulama ve hata mesajları
- Konum servisi kapalı: "Konum kapalı" + Konumu aç
- İzin reddedildi: "Konum izni verilmedi. Yeri haritadan elle seçebilirsin."
- Kalıcı ret: "Konum izni kapalı" + Ayarları aç
- 15 sn içinde konum bulunamazsa: "Konum bulunamadı. Açık bir alanda tekrar dene."

## Durumlar (yükleniyor / boş / hata)
- Konum alınırken ortada yükleniyor
- Konum yoksa harita Türkiye merkezli açılır
- Yer seçilmeden "Bu konumu kullan" pasif

## Veri ve yetki
- Veri yazmaz; sonucu (LatLng) planlama formuna döndürür. İzinler: ACCESS_FINE_LOCATION / ACCESS_COARSE_LOCATION

## Kabul ölçütleri
- İzin verilince harita bulunduğum yerde mavi noktayla açılır (T14.1); izin reddedilse de yer seçilebilir (T14.5)
